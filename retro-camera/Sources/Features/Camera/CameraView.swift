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
    @State private var flashOn = true
    @State private var picked: SourceImage?
    @State private var pickerItem: PhotosPickerItem?
    @State private var isDeveloping = false
    @State private var blink = false
    @State private var shots = 0
    @State private var notice: Notice?

    private var camera: CameraBody { CameraBody(rawValue: model.cameraBody) ?? .pocket }
    private var isLocked: Bool { camera.isPro && !model.entitled }
    private var usesLiveCamera: Bool { access == .granted && picked == nil }
    private var canShoot: Bool { (usesLiveCamera || picked != nil) && !isDeveloping }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            topBar
            viewfinder
                .frame(maxHeight: .infinity)
                .padding(.horizontal, Theme.Spacing.gutter)
            BodyPicker(selected: camera, entitled: model.entitled) { chosen in
                model.cameraBody = chosen.rawValue
            }
            controls
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
        .padding(.top, Theme.Spacing.xs)
        .background(Theme.Darkroom.background)
        .environment(\.colorScheme, .dark)
        .task(id: SessionKey(run: isActive && usesLiveCamera && scenePhase == .active, position: position)) {
            await updateSession()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { access = CameraAccess.current }
        }
        .onChange(of: isActive) { _, active in
            if active { access = CameraAccess.current }
        }
        .onChange(of: pickerItem) { _, item in load(item) }
        .sensoryFeedback(.impact(weight: .medium), trigger: shots)
        .sensoryFeedback(.selection, trigger: model.cameraBody)
        .noticeAlert($notice)
    }

    // MARK: - Parts

    private var topBar: some View {
        HStack {
            Button(flashOn ? "Flash on" : "Flash off", systemImage: flashOn ? "bolt.fill" : "bolt.slash") {
                flashOn.toggle()
            }
            .labelStyle(.iconOnly)
            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
            .foregroundStyle(flashOn ? Theme.Darkroom.accent : Theme.Darkroom.ink)
            .contentTransition(.symbolEffect(.replace))
            .disabled(!usesLiveCamera)
            .opacity(usesLiveCamera ? 1 : 0.4)

            Spacer()
            VStack(spacing: 2) {
                Text(camera.recipe.preset.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.Darkroom.ink)
                    .contentTransition(.opacity)
                Text(camera.line)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.Darkroom.secondary)
                    .contentTransition(.opacity)
            }
            .lineLimit(1)
            .animation(Motion.quick, value: camera)
            Spacer()

            Button("Switch camera", systemImage: "arrow.triangle.2.circlepath") {
                position = position == .back ? .front : .back
            }
            .labelStyle(.iconOnly)
            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
            .foregroundStyle(Theme.Darkroom.ink)
            .disabled(!usesLiveCamera)
            .opacity(usesLiveCamera ? 1 : 0.4)
        }
        .font(.title3)
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private var viewfinder: some View {
        ZStack {
            Theme.Darkroom.panel
            if let picked {
                RenderedPhoto(source: picked, recipe: camera.recipe.withoutFrame, maxPixel: 1200)
                    .accessibilityLabel("Picked photo with \(camera.recipe.preset.name)")
            } else {
                switch access {
                case .granted:
                    CameraPreview(session: capture.session)
                        .accessibilityLabel("Camera viewfinder")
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
                }
            }
            if blink {
                Color.black.transition(.opacity)
            }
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
        .animation(reduceMotion ? nil : Motion.step, value: camera.viewfinderAspect)
    }

    private var controls: some View {
        HStack {
            LastPrintButton(item: roll.first) { item in
                studio.tab = .roll
            }
            Spacer()
            ShutterButton(isLocked: isLocked, isBusy: isDeveloping, isEnabled: canShoot || isLocked) {
                shoot()
            }
            Spacer()
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Image(systemName: "photo.on.rectangle")
                    .font(.title3)
                    .foregroundStyle(Theme.Darkroom.ink)
                    .frame(width: 52, height: 52)
                    .background(Theme.Darkroom.control, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .accessibilityLabel("Pick a photo to develop")
        }
    }

    // MARK: - Actions

    private func updateSession() async {
        if isActive && usesLiveCamera && scenePhase == .active {
            do {
                try await capture.start(position: position)
            } catch {
                access = .unavailable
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
        Task {
            defer { isDeveloping = false }
            if !reduceMotion {
                withAnimation(Motion.shutter) { blink = true }
                try? await Task.sleep(for: .milliseconds(120))
                withAnimation(Motion.shutter) { blink = false }
            }
            let source: SourceImage?
            if let picked {
                source = picked
            } else {
                let data = try? await capture.capture(flash: flashOn && camera.usesFlash)
                source = data.flatMap(SourceImage.init(data:))
            }
            guard let source else {
                notice = Notice(title: "The shot did not come through", message: "Try again in a moment.")
                return
            }
            do {
                try await Darkroom.develop(source, recipe: camera.recipe, in: context)
                studio.showToast("Developed into your roll")
            } catch {
                notice = Notice(title: "Could not develop", message: "There may not be enough space. Try again.")
            }
        }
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

    private struct SessionKey: Equatable {
        let run: Bool
        let position: AVCaptureDevice.Position
    }
}
