import AVFoundation
import Observation
import SwiftData

/// The audio engine and the only code that touches AVFoundation: one looping player per sound in
/// the mix, the sleep timer on wall-clock time, the fade-out over its last stretch, and the night
/// logged to SwiftData when the mix stops. Screens read its state and call its methods.
@Observable
final class Mixer {
    /// The sounds in the mix, in the order they were added.
    private(set) var sounds: [MixSound] = []
    private(set) var isPlaying = false
    /// Minutes until the fade-out ends, or nil to play until stopped.
    private(set) var timerMinutes: Int?
    /// When the mix falls silent, while playing with a timer.
    private(set) var endsAt: Date?
    /// Seconds left on the timer, while playing with a timer.
    private(set) var remainingSeconds: Int?

    /// A stretch shorter than this is a false start, not a night, and is not logged.
    static let minimumLoggedSession: TimeInterval = 60

    @ObservationIgnored private var players: [SoundID: AVAudioPlayer] = [:]
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var sessionStartedAt: Date?
    @ObservationIgnored private var isSeeded = false
    @ObservationIgnored private var interruptionObserver: (any NSObjectProtocol)?
    @ObservationIgnored private let model: AppModel
    @ObservationIgnored private let context: ModelContext

    init(model: AppModel, context: ModelContext) {
        self.model = model
        self.context = context
        timerMinutes = model.timerMinutes
        observeInterruptions()
    }

    var hasSounds: Bool { !sounds.isEmpty }

    func volume(of id: SoundID) -> Double? {
        sounds.first { $0.id == id }?.volume
    }

    /// True when `mix` holds the same sounds as the one loaded now.
    func isCurrent(_ mix: [MixSound]) -> Bool {
        MixSound.sameSounds(mix, sounds)
    }

    /// Adds a sound at the default level, or takes it out of the mix.
    func toggle(_ id: SoundID) {
        if sounds.contains(where: { $0.id == id }) {
            players[id]?.stop()
            players[id] = nil
            sounds.removeAll { $0.id == id }
            return
        }
        let entry = MixSound(id: id, volume: MixSound.defaultVolume)
        sounds.append(entry)
        if isPlaying {
            player(for: entry)?.play()
        }
    }

    func setVolume(_ id: SoundID, to volume: Double) {
        let clamped = min(1, max(MixSound.minVolume, volume))
        guard let index = sounds.firstIndex(where: { $0.id == id }) else { return }
        sounds[index].volume = clamped
        players[id]?.volume = Float(clamped)
    }

    func setTimer(_ minutes: Int?) {
        timerMinutes = minutes
        endsAt = isPlaying ? minutes.map { Date.now.addingTimeInterval(Double($0) * 60) } : nil
        remainingSeconds = nil
        if isPlaying {
            applyLevels(factor: 1)
            startTicker()
        }
    }

    /// The first time the mixer opens in this launch, start from the plan onboarding built.
    func seed(sounds plan: [MixSound], timerMinutes minutes: Int?) {
        guard !isSeeded else { return }
        isSeeded = true
        if sounds.isEmpty {
            load(plan, timerMinutes: minutes)
        }
    }

    /// Replaces the whole mix, e.g. from a saved mix. Keeps playing if it was playing.
    func load(_ mix: [MixSound], timerMinutes minutes: Int?) {
        for (id, player) in players where !mix.contains(where: { $0.id == id }) {
            player.stop()
            players[id] = nil
        }
        sounds = mix
        if isPlaying {
            for entry in mix {
                player(for: entry)?.play()
            }
        }
        setTimer(minutes)
    }

    func play() {
        guard hasSounds, !isPlaying else { return }
        activateAudioSession()
        for entry in sounds {
            player(for: entry)?.play()
        }
        let now = Date.now
        sessionStartedAt = now
        endsAt = timerMinutes.map { now.addingTimeInterval(Double($0) * 60) }
        isPlaying = true
        startTicker()
    }

    func pause() {
        guard isPlaying else { return }
        ticker?.cancel()
        ticker = nil
        // Log first: when the timer ends with the screen off, the app may be suspended soon after
        // the players stop.
        endSession(at: .now)
        for player in players.values {
            player.pause()
        }
        applyLevels(factor: 1)
        isPlaying = false
        endsAt = nil
        remainingSeconds = nil
    }

    func clear() {
        pause()
        for player in players.values {
            player.stop()
        }
        players.removeAll()
        sounds = []
    }

    // MARK: - Players

    private func player(for entry: MixSound) -> AVAudioPlayer? {
        if let existing = players[entry.id] {
            existing.volume = Float(entry.volume)
            return existing
        }
        guard let url = SoundLibrary.sound(entry.id).url,
              let player = try? AVAudioPlayer(contentsOf: url) else { return nil }
        player.numberOfLoops = -1
        player.volume = Float(entry.volume)
        player.prepareToPlay()
        players[entry.id] = player
        return player
    }

    /// During the fade-out every sound sits at `factor` of its own level. The one-second ramp
    /// matches the tick, so the fade is a smooth line rather than steps.
    private func applyLevels(factor: Double, ramp: TimeInterval = 0) {
        for entry in sounds {
            guard let player = players[entry.id] else { continue }
            let target = Float(entry.volume * factor)
            if ramp > 0 {
                player.setVolume(target, fadeDuration: ramp)
            } else {
                player.volume = target
            }
        }
    }

    private func activateAudioSession() {
        let session = AVAudioSession.sharedInstance()
        // Playback keeps the mix going in silent mode and with the screen locked
        // (UIBackgroundModes audio in project.yml); no options means other audio stops.
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
    }

    /// A call or an alarm stops the players; the mixer follows so its state stays true.
    private func observeInterruptions() {
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            let raw = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            guard raw == AVAudioSession.InterruptionType.began.rawValue else { return }
            MainActor.assumeIsolated {
                self?.pause()
            }
        }
    }

    // MARK: - Timer

    private func startTicker() {
        ticker?.cancel()
        ticker = nil
        guard endsAt != nil else { return }
        tick()
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                self?.tick()
            }
        }
    }

    /// Runs on wall-clock time, so the timer still ends on time if the app was suspended.
    private func tick() {
        guard let endsAt else { return }
        let remaining = max(0, Int(endsAt.timeIntervalSinceNow.rounded(.up)))
        let fade = Double(max(1, model.fadeSeconds))
        applyLevels(factor: min(1, Double(remaining) / fade), ramp: 1)
        if remaining <= 0 {
            pause()
            return
        }
        remainingSeconds = remaining
    }

    private func endSession(at endedAt: Date) {
        guard let startedAt = sessionStartedAt else { return }
        sessionStartedAt = nil
        guard endedAt.timeIntervalSince(startedAt) >= Self.minimumLoggedSession else { return }
        context.insert(NightSession(startedAt: startedAt, endedAt: endedAt, timerMinutes: timerMinutes, sounds: sounds))
        try? context.save()
    }
}
