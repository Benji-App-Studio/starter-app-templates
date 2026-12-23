import AVFoundation

/// Plays an affirmation aloud: the person's recording when there is one, otherwise the on-device voice.
final class Speaker {
    private let synthesizer = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?

    /// Plays a recording and returns its length, or nil when the file is missing.
    func play(file: String) -> TimeInterval? {
        stop()
        activate()
        guard let player = try? AVAudioPlayer(contentsOf: VoiceStore.url(file)) else { return nil }
        self.player = player
        player.play()
        return player.duration
    }

    func speak(_ text: String) {
        stop()
        activate()
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
        player?.stop()
        player = nil
    }

    private func activate() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
    }
}
