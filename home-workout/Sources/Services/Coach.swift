import AVFoundation

/// The partner's voice in the player. It says one thing at a time: a new line replaces the one
/// before it and never waits behind it, so the count always lands on its second. A line that is
/// too long for the time it has is left out, not rushed.
///
/// Your music gets quieter while the coach talks and comes back after it.
final class Coach {
    var level = CoachLevel.full {
        didSet { if level != oldValue { stop() } }
    }
    /// 0...1, on top of the phone's own volume.
    var volume = 1.0 {
        didSet { clip?.volume = Float(volume) }
    }

    private let partner: Partner
    private let music = MusicDucker()
    private let synthesizer = AVSpeechSynthesizer()
    private lazy var phoneVoice = Self.bestPhoneVoice()
    private var clip: AVAudioPlayer?
    private var talk: Task<Void, Never>?

    init(partner: Partner, level: CoachLevel = .full, volume: Double = 1) {
        self.partner = partner
        self.level = level
        self.volume = volume
    }

    /// Says the first of `options` that is short enough for `time`, after `wait` seconds. A new
    /// call in that wait replaces this one, so quick taps never pile up. Says nothing when no
    /// option fits, or when the level leaves nothing to say.
    func say(_ options: [CoachLine]..., within time: TimeInterval = .infinity, after wait: TimeInterval = 0) {
        stop()
        let allowed = options.map { lines in lines.filter { level == .full || (level == .counts && $0.isCount) } }
        guard let lines = allowed.first(where: { !$0.isEmpty && length(of: $0) + wait <= time }) else { return }
        talk = Task { [weak self, music] in
            await music.duck()
            if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
            for line in lines {
                guard !Task.isCancelled, let seconds = self?.start(line) else { return }
                try? await Task.sleep(for: .seconds(seconds + line.pause))
            }
            guard !Task.isCancelled else { return }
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
        synthesizer.stopSpeaking(at: .immediate)
        let old = clip
        clip = nil
        // A very short fade, so a line that is cut off does not click.
        old?.setVolume(0, fadeDuration: 0.05)
        Task { [weak self, music] in
            if let old {
                try? await Task.sleep(for: .milliseconds(80))
                old.stop()
            }
            // The next line may already be on. Then the music stays down. With no next line it
            // comes back, also when the coach was stopped before a word was heard.
            if self?.talk == nil { await music.release() }
        }
    }

    // MARK: One line

    /// Starts a line and returns how long it takes.
    private func start(_ line: CoachLine) -> TimeInterval {
        if let recording = recording(of: line) {
            recording.volume = Float(volume)
            recording.play()
            clip = recording
        } else {
            let utterance = AVSpeechUtterance(string: line.text)
            utterance.voice = phoneVoice
            utterance.volume = Float(volume)
            synthesizer.speak(utterance)
        }
        return length(of: line)
    }

    private func length(of lines: [CoachLine]) -> TimeInterval {
        lines.reduce(0) { $0 + length(of: $1) } + lines.dropLast().reduce(0) { $0 + $1.pause }
    }

    private func length(of line: CoachLine) -> TimeInterval {
        // The phone's voice gives no length in advance: this is a little slower than it speaks.
        recording(of: line)?.duration ?? 0.5 + 0.08 * Double(line.text.count)
    }

    private func recording(of line: CoachLine) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: "\(partner.rawValue)-\(line.file)", withExtension: "m4a") else { return nil }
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
