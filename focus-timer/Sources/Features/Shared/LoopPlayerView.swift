import AVFoundation
import UIKit

/// The player behind `LoopView`. It rests while it is off screen and carries on when the app returns.
final class LoopPlayerView: UIView {
    private let player = AVQueuePlayer()
    private var looper: AVPlayerLooper?
    private var ready: NSKeyValueObservation?
    private var returns: (any NSObjectProtocol)?

    override class var layerClass: AnyClass { AVPlayerLayer.self }

    init(url: URL, onReady: @escaping @MainActor @Sendable () -> Void) {
        super.init(frame: .zero)
        backgroundColor = .clear
        player.isMuted = true
        // The screen may sleep as usual: that is the person's choice in Settings.
        player.preventsDisplaySleepDuringVideoPlayback = false
        looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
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
        returns = NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.playIfShown() }
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        playIfShown()
    }

    private func playIfShown() {
        if window == nil { player.pause() } else { player.play() }
    }
}
