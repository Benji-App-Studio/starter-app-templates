@preconcurrency import AVFoundation
import PhotosUI
import SwiftData
import SwiftUI

/// The camera tab: pick a camera body, frame, press the shutter. The film is developed after the
/// shot. With no camera (the simulator) or no permission, a picked photo stands in for the
/// viewfinder and the shutter develops that instead, so every film can still be tried.
struct CameraView: View {
    /// True while this tab is on screen and nothing covers it; the session only runs then.
    let isActive: Bool

    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \RollItem.createdAt, order: .reverse, animation: Motion.step) private var roll: [RollItem]

    @State private var capture = CaptureService()
    @State private var access = CameraAccess.current
    @State private var position = AVCaptureDevice.Position.back
    /// Nil until the person taps the flash; then the camera body no longer decides.
    @State private var flashChoice: Bool?
    @State private var sessionFailed = false
    @State private var picked: SourceImage?
    @State private var pickerItem: PhotosPickerItem?
    @State private var isDeveloping = false
    /// The shutter blades in the viewfinder: 1 open, 0 closed.
    @State private var shutter = 1.0
    @State private var ejected: EjectedPrint?
    @State private var viewfinderFrame = CGRect.zero
    @State private var lastPrintFrame = CGRect.zero
    @State private var shots = 0
    @State private var notice: Notice?

    private var camera: CameraBody { CameraBody(rawValue: model.cameraBody) ?? .pocket }
    private var flashOn: Bool { flashChoice ?? camera.usesFlash }
    private var isLocked: Bool { camera.isPro && !model.entitled }
    private var usesLiveCamera: Bool { access == .granted && picked == nil && !sessionFailed }
    private var canShoot: Bool { (usesLiveCamera || picked != nil) && !isDeveloping }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            CameraTopBar(camera: camera, isLive: usesLiveCamera, flashOn: flashOn) {
                flashChoice = !flashOn
            } onSwitch: {
                position = position == .back ? .front : .back
            }
            viewfinder
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { viewfinderFrame = $0 }
                .frame(maxHeight: .infinity)
                .padding(.horizontal, Theme.Spacing.gutter)
            BodyPicker(selected: camera, entitled: model.entitled) { chosen in
                model.cameraBody = chosen.rawValue
                flashChoice = nil
            }
            controls
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
        .padding(.top, Theme.Spacing.xs)
        .overlay {
            if let ejected {
                EjectedPrintView(print: ejected, viewfinder: viewfinderFrame, button: lastPrintFrame) {
                    self.ejected = nil
                }
                .id(ejected.id)
                .transition(.identity)
            }
        }
        .coordinateSpace(.named(Self.space))
        .modifier(TabBarRoom())
        .background(Theme.Darkroom.background)
        .environment(\.colorScheme, .dark)
        .task(id: SessionKey(run: isActive && usesLiveCamera && scenePhase == .active, position: position)) {
            await updateSession()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshAccess() }
        }
        .onChange(of: isActive) { _, active in
            if active { refreshAccess() }
        }
        .onChange(of: pickerItem) { _, item in load(item) }
        .sensoryFeedback(.impact(weight: .medium), trigger: shots)
        .sensoryFeedback(.selection, trigger: model.cameraBody)
        .noticeAlert($notice)
    }

    // MARK: - Parts

    /// The picture in the camera's own shape, or a message as wide as the page.
    private var viewfinder: some View {
        ZStack {
            if picked != nil || usesLiveCamera {
                frame
            } else {
                message
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.Darkroom.panel, in: .rect(cornerRadius: Theme.Radius.print))
            }
        }
        .animation(Motion.reduced(Motion.step, reduceMotion: reduceMotion), value: camera.viewfinderAspect)
    }

    private var frame: some View {
        ZStack {
            Theme.Darkroom.panel
            if let picked {
                RenderedPhoto(source: picked, recipe: camera.recipe.withoutFrame, maxPixel: 1200)
                    .accessibilityLabel("Picked photo with \(camera.recipe.preset.name)")
            } else {
                CameraPreview(session: capture.session)
                    .accessibilityLabel("Camera viewfinder")
            }
            ApertureBlades(openness: shutter)
                .allowsHitTesting(false)
        }
        .aspectRatio(camera.viewfinderAspect, contentMode: .fit)
        .clipShape(.rect(cornerRadius: Theme.Radius.print))
        .overlay(alignment: .topTrailing) {
            if picked != nil {
                Button("Clear photo", systemImage: "xmark") { picked = nil }
                    .labelStyle(.iconOnly)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.Darkroom.ink)
                    .frame(width: 32, height: 32)
                    .background(.black.opacity(0.5), in: .circle)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .padding(Theme.Spacing.xxs)
            }
        }
    }

    @ViewBuilder private var message: some View {
        if sessionFailed {
            ViewfinderMessage(
                symbol: "exclamationmark.camera",
                title: "The camera did not start",
                line: "Another app may be using it. Try again, or develop a photo you already have.",
                primary: ("Try again", { sessionFailed = false }),
                pickerItem: $pickerItem
            )
        } else {
            switch access {
            case .notAsked:
                ViewfinderMessage(
                    symbol: "camera",
                    title: "\(AppConfig.name) needs the camera to shoot",
                    line: "Photos stay on this phone.",
                    primary: ("Allow camera", { Task { access = await CameraAccess.request() } }),
                    pickerItem: $pickerItem
                )
            case .denied:
                ViewfinderMessage(
                    symbol: "camera.badge.ellipsis",
                    title: "The camera is off for \(AppConfig.name)",
                    line: "Turn it on in Settings, or develop a photo you already have.",
                    primary: ("Open Settings", openSettings),
                    pickerItem: $pickerItem
                )
            case .unavailable:
                ViewfinderMessage(
                    symbol: "camera.metering.unknown",
                    title: "No camera on this device",
                    line: "Pick a photo and the shutter develops it with this camera's film.",
                    primary: nil,
                    pickerItem: $pickerItem
                )
            case .granted:
                // The live camera is on screen instead.
                EmptyView()
            }
        }
    }

    private var controls: some View {
        HStack {
            // The new print arrives here by itself; until then the button keeps the one before.
            LastPrintButton(item: roll.first { $0.id != ejected?.id }) { studio.openPrint($0.id) }
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { lastPrintFrame = $0 }
            Spacer()
            ShutterButton(isLocked: isLocked, isBusy: isDeveloping, isEnabled: canShoot || isLocked) {
                shoot()
            }
            Spacer()
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Image(systemName: "photo.on.rectangle")
                    .font(.title3)
                    .foregroundStyle(Theme.Darkroom.ink)
                    .frame(width: Theme.Size.cameraControl, height: Theme.Size.cameraControl)
                    .background(Theme.Darkroom.control, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Pick a photo to develop")
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    // MARK: - Actions

    private func updateSession() async {
        if isActive && usesLiveCamera && scenePhase == .active {
            do {
                try await capture.start(position: position)
            } catch {
                sessionFailed = true
            }
        } else {
            await capture.stop()
        }
    }

    private func shoot() {
        if isLocked {
            studio.paywallShown = true
            return
        }
        isDeveloping = true
        shots += 1
        // The blades run beside the capture, so they never delay the picture.
        Task { await fireShutter() }
        Task {
            defer { isDeveloping = false }
            let source: SourceImage?
            if let picked {
                source = picked
            } else {
                source = (try? await capture.capture(flash: flashOn)).flatMap(SourceImage.init(data:))
            }
            guard let source else {
                notice = Notice(title: "The shot did not come through", message: "Try again in a moment.")
                return
            }
            do {
                let recipe = camera.recipe
                let item = try await Darkroom.develop(source, recipe: recipe, in: context)
                if let image = await ImageFiles.load(RollFiles.thumbnail(item.id)) {
                    ejected = EjectedPrint(id: item.id, image: image, hasBorder: recipe.frame != .none)
                }
                AccessibilityNotification.Announcement("Developed into your roll").post()
            } catch {
                notice = Notice(title: "Could not develop", message: "There may not be enough space. Try again.")
            }
        }
    }

    private func fireShutter() async {
        guard !reduceMotion else { return }
        await Motion.play(Motion.shutterClose) { shutter = 0 }
        withAnimation(Motion.shutterOpen) { shutter = 1 }
    }

    private func refreshAccess() {
        access = CameraAccess.current
        sessionFailed = false
    }

    private func load(_ item: PhotosPickerItem?) {
        guard let item else { return }
        pickerItem = nil
        Task {
            if let source = await PickedPhoto.source(from: item) {
                picked = source
            } else {
                notice = Notice(title: "Could not open that photo", message: "Try another one.")
            }
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    nonisolated private static let space = "camera"

    private struct SessionKey: Equatable {
        let run: Bool
        let position: AVCaptureDevice.Position
    }
}
