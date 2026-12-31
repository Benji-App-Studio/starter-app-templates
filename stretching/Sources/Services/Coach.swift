import AVFoundation
import Observation

/// Noa's voice. She says one thing at a time and never hurries: a new line replaces the one before it,
/// and a line that is too long for its moment is left out. So the last three seconds of a hold are
/// always counted on the second.
@Observable
final class Coach {
    /// The words of the line that is on now, for the caption. Also set when the voice is off.
    private(set) var caption: String?
    private(set) var level: VoiceLevel
    /// 0...1, on top of the phone's own volume.
    private(set) var volume: Double

    @ObservationIgnored private let music = MusicDucker()
    @ObservationIgnored private let synthesizer = AVSpeechSynthesizer()
    @ObservationIgnored private lazy var phoneVoice = Self.bestPhoneVoice()
    @ObservationIgnored private var clip: AVAudioPlayer?
    @ObservationIgnored private var talk: Task<Void, Never>?

    init(level: VoiceLevel, volume: Double) {
        self.level = level
        self.volume = volume
    }

    /// Works at once, also in the middle of a line.
    func set(level: VoiceLevel, volume: Double) {
        if level != self.level { stop() }
        self.level = level
        self.volume = volume
        clip?.volume = Float(volume)
    }

    /// Says the first of `options` that is short enough for `time`, after `wait` seconds. A new call
    /// during that wait replaces this one, so quick taps never pile up.
    func say(_ options: [CoachLine]..., within time: TimeInterval = .infinity, after wait: TimeInterval = 0) {
        stop()
        guard let lines = options.first(where: { length(of: $0) + wait <= time }) else { return }
        let isHeard = lines.contains(where: isAllowed)
        // The caption is there before the voice, so nothing else flashes up first.
        caption = lines.first.flatMap(words)
        talk = Task { [weak self, music] in
            if isHeard { await music.duck() }
            if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
            for line in lines {
                guard !Task.isCancelled, let seconds = self?.start(line) else { return }
                try? await Task.sleep(for: .seconds(seconds + line.pause))
            }
            guard !Task.isCancelled else { return }
            self?.finishTalk()
            await music.release()
        }
    }

    /// Call about a second before a count, so the music is already quiet when it starts.
    func getReady() {
        guard level != .off else { return }
        Task { [music] in await music.duck() }
    }

    /// Goes quiet now.
    func stop() {
        talk?.cancel()
        talk = nil
        caption = nil
        synthesizer.stopSpeaking(at: .immediate)
        let old = clip
        clip = nil
        // A very short fade, so a line that is cut off does not click.
        old?.setVolume(0, fadeDuration: 0.08)
        Task { [weak self, music] in
            if let old {
                try? await Task.sleep(for: .milliseconds(110))
                old.stop()
            }
            // When the next line is already on, the music stays down for it.
            if self?.talk == nil { await music.release() }
        }
    }

    /// True from the call until the last word.
    var isTalking: Bool { talk != nil }

    // MARK: One line

    private func isAllowed(_ line: CoachLine) -> Bool {
        level == .full || (level == .counts && line.isCount)
    }

    /// The caption of a line. The pose's name and the count are on the screen already.
    private func words(of line: CoachLine) -> String? {
        switch line {
        case .name, .count: nil
        default: line.text
        }
    }

    private func finishTalk() {
        talk = nil
        caption = nil
    }

    /// Starts a line and returns how long it takes. With the voice off, only its caption shows.
    private func start(_ line: CoachLine) -> TimeInterval {
        caption = words(of: line)
        let seconds = length(of: line)
        guard isAllowed(line) else { return seconds }
        if let recording = recording(of: line) {
            recording.volume = Float(volume)
            recording.play()
            clip = recording
        } else {
            let utterance = AVSpeechUtterance(string: line.text)
            utterance.voice = phoneVoice
            utterance.volume = Float(volume)
            // Slower than the phone's normal pace, to match the recordings.
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.86
            synthesizer.speak(utterance)
        }
        return seconds
    }

    private func length(of lines: [CoachLine]) -> TimeInterval {
        lines.reduce(0) { $0 + length(of: $1) } + lines.dropLast().reduce(0) { $0 + $1.pause }
    }

    private func length(of line: CoachLine) -> TimeInterval {
        // The phone's voice gives no length in advance: this is a little slower than it speaks.
        recording(of: line)?.duration ?? 0.6 + 0.09 * Double(line.text.count)
    }

    private func recording(of line: CoachLine) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: "noa-\(line.file)", withExtension: "m4a") else { return nil }
        return try? AVAudioPlayer(contentsOf: url)
    }

    /// The most natural English voice on this phone.
    private static func bestPhoneVoice() -> AVSpeechSynthesisVoice? {
        let current = AVSpeechSynthesisVoice.currentLanguageCode()
        let language = current.hasPrefix("en") ? current : "en-US"
        return AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language == language && !$0.voiceTraits.contains(.isNoveltyVoice) }
            .max { $0.quality.rawValue < $1.quality.rawValue } ?? AVSpeechSynthesisVoice(language: language)
    }
}
