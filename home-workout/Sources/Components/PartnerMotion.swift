import AVFoundation
import SwiftUI

/// Juno or Remy doing a move, not only standing in its pose. A pose with a clip in the bundle
/// (`Resources/Motion/<partner>-<pose>`) plays that clip in a loop. A move with no clip is a
/// hold, like the plank: the still pose breathes a little. With Reduce Motion on, and when
/// `isPlaying` is false, the partner stays still.
///
/// Each clip is silent and starts and ends on the still pose, so it loops with no jump. The moves
/// are MP4 files with a white background: show them on white (`MotionDisc`). The wave (`ready`) and
/// the cheer are MOV files with a clear background and can stand on any color. To add or replace
/// one, put a file with that name in `Resources/Motion`.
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
            .scaleEffect(MotionClips.stillScale(pose: pose), anchor: .top)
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
        let name = partner.art(pose)
        return Bundle.main.url(forResource: name, withExtension: "mp4") ?? Bundle.main.url(forResource: name, withExtension: "mov")
    }

    /// The still of a cheer is drawn in the air, and its clip has room under the feet to land in:
    /// the still is the top part of the clip.
    static func stillScale(pose: String) -> CGFloat {
        pose == "cheer" ? 0.76 : 1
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
    private var isPlaying = false

    init(url: URL) {
        looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        // The clips have no sound. These settings keep the coach's voice and your music as they are.
        player.isMuted = true
        player.allowsExternalPlayback = false
        player.preventsDisplaySleepDuringVideoPlayback = false
        // iOS stops a video when the app goes to the background and does not start it again.
        NotificationCenter.default.addObserver(self, selector: #selector(appIsBack), name: UIApplication.didBecomeActiveNotification, object: nil)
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

    @objc private func appIsBack() {
        setPlaying(isPlaying)
    }

    func setPlaying(_ isPlaying: Bool) {
        self.isPlaying = isPlaying
        if isPlaying {
            player.play()
        } else {
            player.pause()
        }
    }
}
