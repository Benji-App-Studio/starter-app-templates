import AVFoundation

/// Plays the bundled phase cues and soundscape loop, and the optional spoken cue.
/// Everything is local: `Resources/Sounds/*.m4a` and the on-device speech voice.
final class SessionAudio {
    private var cues: [String: AVAudioPlayer] = [:]
    private var loop: AVAudioPlayer?
    private let speech = AVSpeechSynthesizer()

    init() {
        for name in ["cue-inhale", "cue-exhale", "cue-hold", "cue-finish", "cue-tick"] {
            if let player = Self.player(name) {
                player.prepareToPlay()
                cues[name] = player
            }
        }
    }

    func activate() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    func deactivate() {
        loop?.stop()
        speech.stopSpeaking(at: .immediate)
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    func phaseStarted(_ kind: PhaseKind, tone: Tone, voice: Bool) {
        switch tone {
        case .chime:
            switch kind {
            case .inhale: play("cue-inhale", volume: 0.5)
            case .exhale: play("cue-exhale", volume: 0.5)
            case .hold, .rest: play("cue-hold", volume: 0.3)
            }
        case .bell:
            play("cue-hold", volume: kind == .inhale || kind == .exhale ? 0.8 : 0.45)
        case .off:
            break
        }
        if voice {
            let utterance = AVSpeechUtterance(string: kind.spoken)
            utterance.rate = 0.4
            utterance.volume = 0.9
            speech.stopSpeaking(at: .immediate)
            speech.speak(utterance)
        }
    }

    func finished(tone: Tone) {
        if tone != .off { play("cue-finish") }
    }

    func tick() {
        play("cue-tick", volume: 0.5)
    }

    func startLoop(_ soundscape: Soundscape) {
        loop?.stop()
        loop = nil
        guard let file = soundscape.file, let player = Self.player(file) else { return }
        player.numberOfLoops = -1
        player.volume = 0
        player.play()
        player.setVolume(0.55, fadeDuration: 2)
        loop = player
    }

    func pauseLoop() { loop?.pause() }
    func resumeLoop() { loop?.play() }

    private func play(_ name: String, volume: Float = 0.8) {
        guard let player = cues[name] else { return }
        player.currentTime = 0
        player.volume = volume
        player.play()
    }

    private static func player(_ name: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "m4a") else { return nil }
        return try? AVAudioPlayer(contentsOf: url)
    }
}
