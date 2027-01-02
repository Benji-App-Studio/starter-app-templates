import AVFoundation

/// Says the word of a phase. A recording in `Resources/Voice` is used when there is one for the word;
/// if not, the voice of the iPhone reads it, slowly.
final class SpokenCue {
    private let speech = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?

    func say(_ phase: BreathPhase) {
        // A long sentence does not fit in a short breath.
        let word = phase.seconds < 2 && phase.label == nil ? phase.kind.short : phase.title
        stop()
        let file = "voice-" + word.lowercased().replacing(" ", with: "-")
        if let url = Bundle.main.url(forResource: file, withExtension: "m4a"), let player = try? AVAudioPlayer(contentsOf: url) {
            self.player = player
            player.volume = 0.9
            player.play()
        } else {
            let line = AVSpeechUtterance(string: word)
            // The words are English, also on an iPhone in another language.
            line.voice = AVSpeechSynthesisVoice(language: "en-US")
            line.rate = 0.38
            line.volume = 0.9
            speech.speak(line)
        }
    }

    func stop() {
        player?.stop()
        speech.stopSpeaking(at: .immediate)
    }
}
