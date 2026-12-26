import AVFoundation
import SwiftUI

/// Noa in a pose, moving with her breath, for the class player. A pose with a clip in the bundle
/// (`Resources/Motion/<art>.mp4`) plays that clip in a loop: she eases a little deeper into the
/// stretch and comes back. A pose with no clip shows the drawing. With Reduce Motion on she stays
/// still, and when `isPlaying` is false the clip stops where it is.
///
/// Each clip is silent, starts and ends on the drawing, and has the player's stage colour
/// (`Theme.Player.stage`) as its background, so it sits on the stage with no visible edge. To add
/// or replace one, put an MP4 with the drawing's name in `Resources/Motion`.
struct PoseMotion: View {
    let art: String
    /// True while the clock runs. False on pause.
    let isPlaying: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var clipIsReady = false

    var body: some View {
        let clip = reduceMotion ? nil : PoseClips.url(art: art)
        Image(art)
            .resizable()
            .scaledToFit()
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
        Bundle.main.url(forResource: art, withExtension: "mp4")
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
