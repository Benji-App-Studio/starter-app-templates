import AVFoundation
import SwiftUI

/// Juno or Remy doing a move, not only standing in its pose. A move with a clip in the bundle
/// (`Resources/Motion/<partner>-<pose>.mp4`) plays that clip in a loop. A move with no clip is a
/// hold, like the plank: the still pose breathes a little. With Reduce Motion on, and when
/// `isPlaying` is false, the partner stays still.
///
/// Each clip is silent, has a white background, and starts and ends on the still pose, so it loops
/// with no jump. To add or replace one, put an MP4 with that name in `Resources/Motion`.
struct PartnerMotion: View {
    let partner: Partner
    let pose: String
    /// True while the clock runs. False on pause and while the player waits for you.
    let isPlaying: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var clipIsReady = false

    var body: some View {
        let clip = reduceMotion ? nil : MotionClips.url(partner: partner, pose: pose)
        PartnerArt(partner: partner, pose: pose, stage: false)
            // The still stays until the first video frame is on screen, so the disc is never empty.
            .opacity(clip != nil && clipIsReady ? 0 : 1)
            .modifier(Breathing(isOn: clip == nil && isPlaying && !reduceMotion))
            .overlay {
                if let clip {
                    LoopingClip(url: clip, isPlaying: isPlaying, isReady: $clipIsReady)
                }
            }
            .accessibilityHidden(true)
    }
}

/// Finds the clip for a pose. Not every pose has one.
enum MotionClips {
    static func url(partner: Partner, pose: String) -> URL? {
        Bundle.main.url(forResource: partner.art(pose), withExtension: "mp4")
    }
}

/// A slow rise and fall for the holds, so the partner looks alive while you hold the pose.
private struct Breathing: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !isOn)) { timeline in
            let seconds = timeline.date.timeIntervalSinceReferenceDate
            let breath = 0.5 - 0.5 * cos(seconds * 2 * .pi / Motion.breath)
            content.scaleEffect(1 + 0.02 * breath, anchor: .bottom)
        }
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
        // The clips have no sound. These settings keep the coach's voice and your music as they are.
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
