import AVFoundation

/// Everything you hear in a session. The reeds run without a break and only their loudness changes with
/// the bellows, so they start and stop without a click. All of it ships in the app.
final class SessionAudio {
    private var cues: [String: AVAudioPlayer] = [:]
    private var reeds: [String: AVAudioPlayer] = [:]
    private var loop: AVAudioPlayer?
    private let words = SpokenCue()
    private var closing: Task<Void, Never>?
    private let isQuiet: Bool
    private static let reedLevel = 0.85

    init(isQuiet: Bool) { self.isQuiet = isQuiet }

    func open() {
        closing?.cancel()
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(isQuiet ? .ambient : .playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    func close() {
        quiet()
        loop?.stop()
        words.stop()
        reeds.values.forEach { $0.stop() }
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    /// Silent, but ready to go on.
    func pause() {
        quiet()
        loop?.pause()
        words.stop()
    }

    // MARK: The reeds

    /// Makes the reeds as loud as the bellows is fast. Called many times a second.
    func breathe(_ frame: BreathFrame, kind: Category, tone: Tone) {
        let name = frame.phase.kind == .inhale ? "in" : "out"
        let loud = tone == .reeds ? pow(frame.flow, 0.7) * Self.reedLevel : 0
        for (key, player) in reeds where key != "reed-\(kind.rawValue)-\(name)" {
            player.setVolume(0, fadeDuration: 0.08)
        }
        let current = "reed-\(kind.rawValue)-\(name)"
        guard loud > 0 else {
            reeds[current]?.setVolume(0, fadeDuration: 0.08)
            return
        }
        guard let player = reed(current) else { return }
        if !player.isPlaying { player.play() }
        player.setVolume(Float(loud), fadeDuration: 0.05)
    }

    private func reed(_ name: String) -> AVAudioPlayer? {
        if let player = reeds[name] { return player }
        guard let player = Self.player(name, type: "caf") else { return nil }
        player.numberOfLoops = -1
        player.volume = 0
        reeds[name] = player
        return player
    }

    private func quiet() {
        reeds.values.forEach { $0.setVolume(0, fadeDuration: 0.12) }
        closing?.cancel()
        closing = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(160))
            guard !Task.isCancelled else { return }
            self?.reeds.values.forEach { $0.pause() }
        }
    }

    // MARK: Cues

    func phaseStarted(_ phase: BreathPhase, tone: Tone, voice: Bool) {
        let moves = phase.kind == .inhale || phase.kind == .exhale
        switch tone {
        case .chime:
            play(phase.kind == .inhale ? "cue-inhale" : moves ? "cue-exhale" : "cue-hold", volume: moves ? 0.5 : 0.3)
        case .bell:
            play("cue-hold", volume: moves ? 0.8 : 0.45)
        case .reeds, .off:
            break
        }
        if voice { words.say(phase) }
    }

    /// The end: the reeds go quiet, one bell, and the sound behind fades away.
    func finished(tone: Tone) {
        quiet()
        if tone != .off { play("cue-finish", volume: 0.5) }
        loop?.setVolume(0, fadeDuration: 2.5)
    }

    func play(_ name: String, volume: Float) {
        if cues[name] == nil { cues[name] = Self.player(name, type: "m4a") }
        guard let player = cues[name] else { return }
        player.currentTime = 0
        player.volume = volume
        player.play()
    }

    // MARK: The sound behind

    func startLoop(_ soundscape: Soundscape) {
        loop?.stop()
        loop = nil
        guard let file = soundscape.file, let player = Self.player(file, type: "m4a") else { return }
        player.numberOfLoops = -1
        player.volume = 0
        player.play()
        player.setVolume(0.4, fadeDuration: 2)
        loop = player
    }

    func resumeLoop() { loop?.play() }

    private static func player(_ name: String, type: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: type) else { return nil }
        return try? AVAudioPlayer(contentsOf: url)
    }
}
