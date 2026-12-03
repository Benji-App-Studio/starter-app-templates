import AVFoundation
import Observation
import SwiftData

/// The audio engine and the only code that touches AVFoundation: one looping player per sound in
/// the mix, the sleep timer on wall-clock time, the fade-out over its last stretch, and the night
/// logged to SwiftData when the mix stops. Screens read its state and call its methods.
///
/// A call, an alarm or another app *holds* the mix rather than stopping it: the players pause, the
/// timer keeps its wall-clock end, the night so far is saved, and when the interruption ends (or
/// the person presses play) the same night carries on.
@Observable
final class Mixer {
    /// The sounds in the mix, in the order they were added.
    private(set) var sounds: [MixSound] = [] {
        didSet { defaults.set(MixSound.encode(sounds), forKey: Keys.sounds) }
    }
    private(set) var isPlaying = false
    /// Paused by the system (a call, another app, headphones out), not by the person.
    private(set) var isHeld = false
    /// Why the mix is held or did not start, for the line under the play button.
    private(set) var note: PlaybackNote?
    /// The mix just cleared, until the next change, so it can be put back.
    private(set) var cleared: ClearedMix?
    /// Minutes until the fade-out ends, or nil to play until stopped.
    private(set) var timerMinutes: Int? {
        // 0 is stored for "plays until stopped", so a missing key still means "never set".
        didSet { defaults.set(timerMinutes ?? 0, forKey: Keys.timerMinutes) }
    }
    /// When the mix falls silent, while playing with a timer.
    private(set) var endsAt: Date?
    /// Seconds left on the timer, while playing with a timer.
    private(set) var remainingSeconds: Int?
    /// The name the mini player and the mixer sheet show: a curated mix's title or a saved name.
    var title = NightPlan.title {
        didSet { defaults.set(title, forKey: Keys.title) }
    }

    /// A stretch shorter than this is a false start, not a night, and is not logged.
    static let minimumLoggedSession: TimeInterval = 60
    /// A hold longer than this ended the night: play starts a new one, and a late "resume" from
    /// iOS is ignored so sound never starts on its own hours later.
    static let holdLimit: TimeInterval = 30 * 60

    @ObservationIgnored private var players: [SoundID: AVAudioPlayer] = [:]
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var sessionStartedAt: Date?
    /// The night already written to SwiftData when the mix was held; updated, not duplicated, when
    /// the same night carries on.
    @ObservationIgnored private var loggedSession: NightSession?
    @ObservationIgnored private var heldStartedAt: Date?
    @ObservationIgnored private var heldAt: Date?
    @ObservationIgnored private var isSeeded = false
    @ObservationIgnored private var interruptionObserver: (any NSObjectProtocol)?
    @ObservationIgnored private var routeObserver: (any NSObjectProtocol)?
    @ObservationIgnored private let model: AppModel
    /// The last mix, so the app opens on what was playing rather than on the onboarding plan.
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let context: ModelContext

    init(model: AppModel, context: ModelContext, defaults: UserDefaults = .standard) {
        self.model = model
        self.context = context
        // Set before `defaults`, while init is still in its first phase, so it does not overwrite
        // the last mix's stored timer.
        timerMinutes = model.timerMinutes
        self.defaults = defaults
        observeInterruptions()
        observeRouteChanges()
    }

    var hasSounds: Bool { !sounds.isEmpty }
    /// Playing, or held by the system with the night still open.
    private var isRunning: Bool { isPlaying || isHeld }

    /// A hold that can no longer carry on the same night: its timer ran out, or it has lasted
    /// longer than `holdLimit`.
    private var holdHasLapsed: Bool {
        guard isHeld else { return false }
        if let endsAt, endsAt <= .now { return true }
        return heldAt.map { Date.now.timeIntervalSince($0) > Self.holdLimit } ?? false
    }

    /// Ends a hold that has lapsed, so the screen stops saying "paused" about a night that is over.
    /// Called when the app comes back to the front.
    func endLapsedHold() {
        if holdHasLapsed { pause() }
    }

    func volume(of id: SoundID) -> Double? {
        sounds.first { $0.id == id }?.volume
    }

    /// Adds a sound at the default level, or takes it out of the mix.
    func toggle(_ id: SoundID) {
        cleared = nil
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
        endsAt = isRunning ? minutes.map { Date.now.addingTimeInterval(Double($0) * 60) } : nil
        remainingSeconds = nil
        if isRunning {
            applyLevels(factor: 1)
            startTicker()
        }
    }

    /// The first time the mixer opens in this launch: the last mix if there is one, otherwise the
    /// plan onboarding built.
    func seed(sounds plan: [MixSound], timerMinutes minutes: Int?) {
        guard !isSeeded else { return }
        isSeeded = true
        guard sounds.isEmpty else { return }
        // An empty last mix (cleared, or onboarding's preview stopped) falls back to the plan.
        let stored = defaults.data(forKey: Keys.sounds).map(MixSound.decode) ?? []
        if !stored.isEmpty {
            let storedTitle = defaults.string(forKey: Keys.title) ?? NightPlan.title
            let storedMinutes = defaults.integer(forKey: Keys.timerMinutes)
            load(stored, timerMinutes: storedMinutes > 0 ? storedMinutes : nil)
            title = storedTitle
        } else {
            load(plan, timerMinutes: minutes)
            title = NightPlan.title
        }
    }

    /// Lets the next `seed` load the plan again, after Reset in development builds.
    func forgetSeed() {
        isSeeded = false
        for key in [Keys.sounds, Keys.title, Keys.timerMinutes] {
            defaults.removeObject(forKey: key)
        }
    }

    /// Replaces the whole mix, e.g. from a saved mix. Keeps playing if it was playing.
    func load(_ mix: [MixSound], timerMinutes minutes: Int?) {
        cleared = nil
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

    /// Starts the mix, or carries on a held one. If the sound cannot start, says so and stays put.
    func play() {
        guard hasSounds, !isPlaying else { return }
        if isHeld {
            // A hold that lapsed ended that night; pressing play starts a new one.
            if holdHasLapsed {
                pause()
            } else {
                resume()
                return
            }
        }
        guard startPlayers() else { return }
        let now = Date.now
        sessionStartedAt = now
        endsAt = timerMinutes.map { now.addingTimeInterval(Double($0) * 60) }
        isPlaying = true
        startTicker()
    }

    /// The person stops the mix: the night is logged and the timer resets.
    func pause() {
        guard isRunning else { return }
        ticker?.cancel()
        ticker = nil
        // Log first: when the timer ends with the screen off, the app may be suspended soon after
        // the players stop.
        if isPlaying {
            endSession(at: .now)
        }
        for player in players.values {
            player.pause()
        }
        applyLevels(factor: 1)
        isPlaying = false
        endHold()
        endsAt = nil
        remainingSeconds = nil
    }

    /// Empties the mixer, keeping what was there for Undo.
    func clear() {
        let previous = ClearedMix(sounds: sounds, timerMinutes: timerMinutes)
        pause()
        for player in players.values {
            player.stop()
        }
        players.removeAll()
        sounds = []
        note = nil
        cleared = previous.sounds.isEmpty ? nil : previous
    }

    /// Puts the cleared mix back, stopped, with its timer.
    func undoClear() {
        guard let cleared else { return }
        load(cleared.sounds, timerMinutes: cleared.timerMinutes)
    }

    // MARK: - Held by the system

    /// A call or another app took the sound: pause the players, keep the timer's end, save the
    /// night so far in case the app is not woken again.
    private func hold(_ reason: PlaybackNote) {
        guard isPlaying else { return }
        heldStartedAt = sessionStartedAt
        heldAt = .now
        endSession(at: .now)
        for player in players.values {
            player.pause()
        }
        isPlaying = false
        isHeld = true
        note = reason
    }

    /// The same night carries on. If the timer ran out meanwhile, the night is already over.
    private func resume() {
        guard isHeld else { return }
        if holdHasLapsed {
            pause()
            return
        }
        guard startPlayers() else { return }
        sessionStartedAt = heldStartedAt ?? .now
        heldStartedAt = nil
        heldAt = nil
        isHeld = false
        isPlaying = true
        startTicker()
    }

    private func endHold() {
        isHeld = false
        heldStartedAt = nil
        heldAt = nil
        loggedSession = nil
        if note != .couldNotStart {
            note = nil
        }
    }

    /// Activates the session and starts every loop. False (with a note) when the sound cannot start.
    private func startPlayers() -> Bool {
        let started = activateAudioSession()
            && sounds.compactMap { player(for: $0) }.map { $0.play() }.contains(true)
        if started {
            note = nil
            cleared = nil
        } else {
            note = .couldNotStart
        }
        return started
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

    /// True when the session is ready to play. It fails while a call holds the audio.
    private func activateAudioSession() -> Bool {
        let session = AVAudioSession.sharedInstance()
        do {
            // Playback keeps the mix going in silent mode and with the screen locked
            // (UIBackgroundModes audio in project.yml); no options means other audio stops.
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
            return true
        } catch {
            return false
        }
    }

    /// A call, an alarm or another app holds the mix; when it ends with "should resume", the mix
    /// carries on by itself, otherwise the note asks the person to press play.
    private func observeInterruptions() {
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            // Read the values here: the notification itself is not Sendable.
            let type = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            let options = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            MainActor.assumeIsolated {
                self?.handleInterruption(type: type, options: options)
            }
        }
    }

    private func handleInterruption(type: UInt?, options: UInt) {
        switch type {
        case AVAudioSession.InterruptionType.began.rawValue:
            hold(.interrupted)
        case AVAudioSession.InterruptionType.ended.rawValue:
            guard isHeld else { return }
            if holdHasLapsed {
                pause()
            } else if AVAudioSession.InterruptionOptions(rawValue: options).contains(.shouldResume) {
                resume()
            } else {
                note = .tookOver
            }
        default:
            break
        }
    }

    /// Headphones or a Bluetooth speaker going away pauses the mix instead of playing it out loud.
    private func observeRouteChanges() {
        routeObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            let reason = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
            guard reason == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue else { return }
            MainActor.assumeIsolated {
                self?.hold(.outputRemoved)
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

    /// Runs on wall-clock time, so the timer still ends on time if the app was suspended. While the
    /// mix is held the countdown keeps going, and the night ends at the timer as planned.
    private func tick() {
        guard let endsAt else { return }
        let remaining = max(0, Int(endsAt.timeIntervalSinceNow.rounded(.up)))
        let fade = Double(max(1, model.fadeSeconds))
        if isPlaying {
            applyLevels(factor: min(1, Double(remaining) / fade), ramp: 1)
        }
        if remaining <= 0 {
            pause()
            return
        }
        remainingSeconds = remaining
    }

    /// Writes the night, or extends the one already written when a held mix carried on.
    private func endSession(at endedAt: Date) {
        guard let startedAt = sessionStartedAt else { return }
        sessionStartedAt = nil
        if let loggedSession {
            loggedSession.endedAt = endedAt
            loggedSession.soundsData = MixSound.encode(sounds)
            loggedSession.timerMinutes = timerMinutes
        } else {
            guard endedAt.timeIntervalSince(startedAt) >= Self.minimumLoggedSession else { return }
            let session = NightSession(startedAt: startedAt, endedAt: endedAt, timerMinutes: timerMinutes, sounds: sounds)
            context.insert(session)
            loggedSession = session
        }
        try? context.save()
    }

    private enum Keys {
        static let sounds = "mixer.sounds"
        static let title = "mixer.title"
        static let timerMinutes = "mixer.timerMinutes"
    }
}
