import AVFoundation
import UIKit

/// The player behind `LoopView`: one silent, see-through clip that runs round and round, or once. It rests while
/// it is off screen or told to, and carries on when the app returns.
final class LoopPlayerView: UIView {
    private let player = AVQueuePlayer()
    private var looper: AVPlayerLooper?
    private var ready: NSKeyValueObservation?
    private var returns: (any NSObjectProtocol)?
    var isPlaying = true { didSet { update() } }

    override class var layerClass: AnyClass { AVPlayerLayer.self }

    init(url: URL, loops: Bool = true, onReady: @escaping @MainActor @Sendable () -> Void) {
        super.init(frame: .zero)
        backgroundColor = .clear
        isUserInteractionEnabled = false
        player.isMuted = true
        player.allowsExternalPlayback = false
        // The screen may sleep as usual while Posy moves.
        player.preventsDisplaySleepDuringVideoPlayback = false
        if loops {
            looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
        } else {
            player.actionAtItemEnd = .pause
            player.insert(AVPlayerItem(url: url), after: nil)
        }
        if let layer = layer as? AVPlayerLayer {
            layer.player = player
            layer.videoGravity = .resizeAspect
            // A pixel format with alpha keeps the background clear.
            layer.pixelBufferAttributes = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
            ready = layer.observe(\.isReadyForDisplay, options: [.initial, .new]) { layer, _ in
                guard layer.isReadyForDisplay else { return }
                Task { @MainActor in onReady() }
            }
        }
        // iOS stops a video in the background and does not start it again.
        returns = NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.update() }
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        update()
    }

    func stop() {
        player.pause()
        if let returns { NotificationCenter.default.removeObserver(returns) }
        returns = nil
    }

    private func update() {
        if window != nil, isPlaying { player.play() } else { player.pause() }
    }
}
