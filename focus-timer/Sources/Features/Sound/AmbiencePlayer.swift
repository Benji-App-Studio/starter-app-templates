import AVFoundation

/// Loops one background sound, fading between them. It keeps playing with the screen locked (the
/// `audio` background mode) and mixes with other audio.
final class AmbiencePlayer {
    private var player: AVAudioPlayer?
    private var current: Ambience = .off
    private var volume: Float = 0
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
        self.volume = Float(volume)
        if ambience == current {
            player?.setVolume(self.volume, fadeDuration: 0.1)
            return
        }
        fadeOut()
        current = ambience
        Task {
            await Self.prepareSession(playing: ambience.url != nil)
            // Another sound may have been picked while the session woke up.
            guard current == ambience, player == nil, let url = ambience.url,
                  let next = try? AVAudioPlayer(contentsOf: url) else { return }
            next.numberOfLoops = -1
            next.volume = 0
            next.play()
            next.setVolume(self.volume, fadeDuration: Self.fade)
            player = next
        }
    }

    /// Waking the audio session can take a moment, so it happens off the main thread. The person
    /// chose the sound, so it plays with the ring switch off too; without one, effects follow it.
    @concurrent
    private nonisolated static func prepareSession(playing: Bool) async {
        let session = AVAudioSession.sharedInstance()
        if playing {
            try? session.setCategory(.playback, options: .mixWithOthers)
            try? session.setActive(true)
        } else {
            try? session.setCategory(.ambient)
        }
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
