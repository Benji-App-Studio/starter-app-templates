import AVFoundation
import SwiftUI

/// Noa in a pose, moving with her breath. A pose with a clip in the bundle
/// (`Resources/Motion/<art>.mov`) plays that clip in a loop: she eases a little deeper into the
/// stretch and comes back. A pose with no clip shows the drawing. With Reduce Motion on she stays
/// still, and when `isPlaying` is false the clip stops where it is.
///
/// Each clip is silent, starts and ends on the drawing, and has a transparent background (HEVC with
/// alpha), so she can stand anywhere in the room. To add or replace one, put a MOV with the drawing's
/// name in `Resources/Motion`.
struct PoseMotion: View {
    let art: String
    /// False stops her where she is, for example on pause.
    var isPlaying = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var clipIsReady = false

    var body: some View {
        let clip = reduceMotion ? nil : PoseClips.url(art: art)
        Image(art)
            .resizable()
            .scaledToFit()
            .accessibilityHidden(true)
            // The drawing stays until the first video frame is on screen, so the stage is never empty.
            .opacity(clip != nil && clipIsReady ? 0 : 1)
            .overlay {
                if let clip {
                    LoopingClip(url: clip, isPlaying: isPlaying, isReady: $clipIsReady)
                        .opacity(clipIsReady ? 1 : 0)
                }
            }
    }
}

/// Finds the clip for a drawing. A drawing with no clip is shown as a still.
enum PoseClips {
    static func url(art: String) -> URL? {
        Bundle.main.url(forResource: art, withExtension: "mov")
    }
}

/// A silent video that loops for as long as `isPlaying` is true.
private struct LoopingClip: UIViewRepresentable {
    let url: URL
    let isPlaying: Bool
    @Binding var isReady: Bool

    func makeUIView(context: Context) -> ClipView {
        let view = ClipView(url: url)
        view.onReady = { isReady = true }
        return view
    }

    func updateUIView(_ view: ClipView, context: Context) {
        view.setPlaying(isPlaying)
    }

    static func dismantleUIView(_ view: ClipView, coordinator: ()) {
        view.setPlaying(false)
    }
}

private final class ClipView: UIView {
    override static var layerClass: AnyClass { AVPlayerLayer.self }

    var onReady: (() -> Void)?
    private let player = AVQueuePlayer()
    private let looper: AVPlayerLooper
    private var readiness: NSKeyValueObservation?

    init(url: URL) {
        looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        // The clips have no sound. These settings keep Noa's voice cues and your music as they are.
        player.isMuted = true
        player.allowsExternalPlayback = false
        player.preventsDisplaySleepDuringVideoPlayback = false
        guard let layer = layer as? AVPlayerLayer else { return }
        layer.player = player
        // Without this the transparent parts of a clip are black.
        layer.pixelBufferAttributes = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        layer.videoGravity = .resizeAspect
        readiness = layer.observe(\.isReadyForDisplay, options: [.initial, .new]) { [weak self] _, change in
            guard change.newValue == true else { return }
            Task { @MainActor in self?.onReady?() }
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("ClipView is made in code")
    }

    func setPlaying(_ isPlaying: Bool) {
        if isPlaying {
            player.play()
        } else {
            player.pause()
        }
    }
}
