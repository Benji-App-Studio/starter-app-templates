import AVFoundation
import Observation

/// On-device text-to-speech. No network, no recordings.
@Observable
final class Speaker: NSObject {
    /// Some words in one language. A card can hold two.
    struct Line {
        let text: String
        let language: String
    }

    @ObservationIgnored private let synthesizer = AVSpeechSynthesizer()
    @ObservationIgnored private var voices: [String: AVSpeechSynthesisVoice] = [:]
    @ObservationIgnored private let session = SpeechSession()

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, language: String) {
        speak([Line(text: text, language: language)])
    }

    /// Reads the lines one after the other, each with a voice of its own language.
    func speak(_ lines: [Line]) {
        let spoken = lines.filter { CardSide(text: $0.text).isSpoken }
        guard !spoken.isEmpty else { return }
        stop()
        Task { await session.begin() }
        for (index, line) in spoken.enumerated() {
            let utterance = AVSpeechUtterance(string: line.text)
            utterance.voice = voice(for: line.language)
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.95
            utterance.preUtteranceDelay = index == 0 ? 0 : 0.35
            synthesizer.speak(utterance)
        }
    }

    func stop() {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
    }

    /// The most natural voice on this phone for a language. People can add better ones in iOS Settings.
    private func voice(for language: String) -> AVSpeechSynthesisVoice? {
        if let known = voices[language] { return known }
        let best = AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language == language && !$0.voiceTraits.contains(.isNoveltyVoice) }
            .max { $0.quality.rawValue < $1.quality.rawValue } ?? AVSpeechSynthesisVoice(language: language)
        voices[language] = best
        return best
    }
}

extension Speaker: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in release() }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in release() }
    }

    private func release() {
        guard !synthesizer.isSpeaking else { return }
        Task { await session.end() }
    }
}
