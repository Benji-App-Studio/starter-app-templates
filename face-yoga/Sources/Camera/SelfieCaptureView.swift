@preconcurrency import AVFoundation
import PhotosUI
import SwiftUI

/// The progress-photo screen: the live front camera with an outline and a shutter, or, when the
/// camera cannot be used, what is wrong and what to do. Every state offers the photo library, so
/// a photo can always be added. Always dark, like a camera.
struct SelfieCaptureView: View {
    let caption: String
    var closeLabel = "Close"
    /// Adds a text button under the camera-state card (onboarding: "Skip for now").
    var skipTitle: String?
    let onPhoto: (UIImage) -> Void
    let onClose: () -> Void

    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var access = CameraAccess.current
    @State private var service = CaptureService()
    @State private var isRunning = false
    @State private var isCapturing = false
    /// Set when the session could not start; replaces the live picture with an explanation.
    @State private var failure: String?
    /// A shot or a library pick that did not work; the camera stays up.
    @State private var notice: Notice?
    @State private var picked: PhotosPickerItem?
    @State private var showsLibrary = false
    @State private var shots = 0

    private var showsCamera: Bool { access == .granted && failure == nil }

    var body: some View {
        ZStack {
            Theme.camera.ignoresSafeArea()
            if showsCamera {
                CameraPreview(session: service.session)
                    .ignoresSafeArea()
                    .opacity(isRunning ? 1 : 0)
                    .animation(Motion.screen, value: isRunning)
                    .accessibilityLabel("Camera preview")
                HeadOutline()
                    .stroke(Theme.accent, lineWidth: 3)
                    .aspectRatio(0.82, contentMode: .fit)
                    .padding(.horizontal, Theme.Spacing.section)
                    .padding(.bottom, Theme.Size.shutter + Theme.Spacing.section)
                    .accessibilityHidden(true)
            } else {
                CameraStateCard(access: access, failure: failure, onChoosePhoto: { showsLibrary = true },
                                onOpenSettings: openSettings, onAllow: { Task { await request() } },
                                onRetry: { Task { await startIfAllowed() } },
                                skipTitle: skipTitle, onSkip: onClose)
                    .padding(.horizontal, Theme.Spacing.gutter)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.onArt)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .background(Theme.scrim.opacity(0.45), in: .circle)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(closeLabel)
            }
            .padding(.horizontal, Theme.Spacing.md)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if showsCamera {
                VStack(spacing: Theme.Spacing.md) {
                    Text(caption)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.onArt)
                        .multilineTextAlignment(.center)
                    HStack {
                        Button { showsLibrary = true } label: {
                            Image(systemName: "photo.on.rectangle")
                                .font(.title3)
                                .foregroundStyle(Theme.onArt)
                                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Choose a photo")
                        Spacer()
                        ShutterButton(isBusy: isCapturing, action: capture)
                            .disabled(!isRunning)
                        Spacer()
                        Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
                .dynamicTypeSize(...Theme.denseTypeLimit)
            }
        }
        .environment(\.colorScheme, .dark)
        .photosPicker(isPresented: $showsLibrary, selection: $picked, matching: .images)
        .noticeAlert($notice)
        .sensoryFeedback(.impact(weight: .medium), trigger: shots)
        .task { await begin() }
        .onDisappear { Task { await service.stop() } }
        .onChange(of: scenePhase) { _, phase in
            // Back from Settings: the permission may have changed.
            if phase == .active { Task { await refresh() } }
        }
        .onChange(of: picked) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
    }

    private func begin() async {
        if access == .notAsked { await request() } else { await startIfAllowed() }
    }

    private func request() async {
        access = await CameraAccess.request()
        await startIfAllowed()
    }

    private func refresh() async {
        let now = CameraAccess.current
        guard now != access else { return }
        access = now
        await startIfAllowed()
    }

    private func startIfAllowed() async {
        guard access == .granted else { return }
        do {
            try await service.start()
            failure = nil
            isRunning = true
        } catch {
            isRunning = false
            failure = error.localizedDescription
        }
    }

    private func capture() {
        guard !isCapturing else { return }
        isCapturing = true
        shots += 1
        Task {
            defer { isCapturing = false }
            do {
                let data = try await service.capture()
                guard let image = UIImage(data: data) else { throw CaptureError.noImage }
                onPhoto(image)
            } catch {
                notice = Notice(title: "Photo not taken", message: error.localizedDescription)
            }
        }
    }

    private func load(_ item: PhotosPickerItem) async {
        defer { picked = nil }
        guard let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) else {
            notice = Notice(title: "Photo not added", message: "That picture could not be opened. Choose another one.")
            return
        }
        onPhoto(image)
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }
}
