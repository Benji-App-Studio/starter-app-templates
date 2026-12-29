import AVFoundation

/// Loops one background sound, fading between them. It keeps playing with the screen locked (the
/// `audio` background mode) and mixes with other audio.
final class AmbiencePlayer {
    private var player: AVAudioPlayer?
    private var current: Ambience = .off
    private var interruption: (any NSObjectProtocol)?
    private static let fade: TimeInterval = 0.8

    init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        // A phone call stops the player; carry on when it is over.
        interruption = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
        ) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            guard raw == AVAudioSession.InterruptionType.ended.rawValue else { return }
            MainActor.assumeIsolated { _ = self?.player?.play() }
        }
    }

    func play(_ ambience: Ambience, volume: Double) {
        if ambience == current {
            player?.setVolume(Float(volume), fadeDuration: 0.1)
            return
        }
        fadeOut()
        current = ambience
        guard let url = ambience.url, let next = try? AVAudioPlayer(contentsOf: url) else {
            try? AVAudioSession.sharedInstance().setCategory(.ambient)
            return
        }
        // The person chose this sound, so it plays with the ring switch off too.
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        next.numberOfLoops = -1
        next.volume = 0
        next.play()
        next.setVolume(Float(volume), fadeDuration: Self.fade)
        player = next
    }

    private func fadeOut() {
        guard let old = player else { return }
        player = nil
        old.setVolume(0, fadeDuration: Self.fade)
        Task {
            try? await Task.sleep(for: .seconds(Self.fade))
            old.stop()
        }
    }
}
