import Foundation
import Observation

/// Turns pitch readings into what the dial shows: which string is being tuned, how many cents off
/// it is, and when it has settled in tune. Readings come from the microphone or, in debug builds,
/// from the synthetic test tone.
@Observable
final class TunerEngine {
    enum Status: Equatable {
        /// Not started, or stopped while the tab is hidden.
        case idle
        case listening
        /// Microphone permission was refused; the tab offers Settings.
        case denied
        /// No input device (rare on iPhone, possible in the Simulator).
        case unavailable
    }

    private(set) var status: Status = .idle
    /// Index of the string being tuned, low to high.
    private(set) var activeString: Int?
    /// The note actually heard, as MIDI.
    private(set) var heardMIDI: Int?
    /// Smoothed offset from the active string's target, clamped to ±50 for the dial.
    private(set) var cents: Double = 0
    private(set) var hasSignal = false
    private(set) var isInTune = false
    /// Strings that reached tune since the tuning was last changed.
    private(set) var tunedStrings: Set<Int> = []
    /// Goes up each time a string settles in tune; the view's haptic follows it.
    private(set) var inTuneEvents = 0
    /// Goes up when every string is tuned.
    private(set) var allTunedEvents = 0
    private(set) var isTestTonePlaying = false

    /// The cents band that counts as in tune, and how long a note must stay inside it.
    static let tolerance = 4.0
    static let settleTime: TimeInterval = 0.35
    /// Silence before the dial goes back to "Pluck a string".
    static let silenceTimeout: TimeInterval = 1.2
    static let range = 50.0

    private var notes: [Int] = []
    private var a4 = 440.0
    private var auto = true
    private let microphone = MicrophoneInput()
    private let testTone = TestToneSource()
    private let player = ChordPlayer()
    private var recent: [Double] = []
    private var lastSignal: Date = .distantPast
    private var inTuneSince: Date?
    /// Readings are ignored until then, so the reference pluck from the speaker is not tuned against.
    private var ignoreUntil: Date = .distantPast
    private var silenceTask: Task<Void, Never>?

    var allTuned: Bool { !notes.isEmpty && tunedStrings.count == notes.count }

    /// Sets the strings to tune. Changing the tuning or reference clears the tuned marks.
    func configure(notes: [Int], a4: Double, auto: Bool) {
        if notes != self.notes || a4 != self.a4 {
            tunedStrings = []
            activeString = nil
            resetReading()
        }
        self.notes = notes
        self.a4 = a4
        self.auto = auto
    }

    /// Picks a string by hand (AUTO off) and plays its target note so the ear has a reference.
    func select(string index: Int, playReference: Bool) {
        guard notes.indices.contains(index) else { return }
        activeString = index
        resetReading()
        if playReference {
            ignoreUntil = .now.addingTimeInterval(2.5)
            player.pluck(frequency: PitchMath.frequency(midi: notes[index], a4: a4))
        }
    }

    func start() async {
        guard status != .listening else { return }
        switch MicrophoneInput.permission {
        case .denied:
            status = .denied
            return
        case .undetermined:
            guard await MicrophoneInput.requestPermission() else {
                status = .denied
                return
            }
        default:
            break
        }
        do {
            try microphone.start { [weak self] reading in self?.handle(reading) }
            status = .listening
        } catch {
            status = .unavailable
        }
        watchSilence()
    }

    func stop() {
        microphone.stop()
        stopTestTone()
        silenceTask?.cancel()
        silenceTask = nil
        if status == .listening { status = .idle }
    }

    /// Debug: plucks a synthetic string that starts `detuneCents` off and glides into tune.
    func playTestTone(string index: Int, detuneCents: Double) {
        guard notes.indices.contains(index) else { return }
        if !auto { activeString = index }
        isTestTonePlaying = true
        ignoreUntil = .distantPast
        testTone.pluck(frequency: PitchMath.frequency(midi: notes[index], a4: a4), detuneCents: detuneCents) { [weak self] reading in
            guard let self else { return }
            if let reading {
                self.handle(reading, force: true)
            } else {
                self.isTestTonePlaying = false
            }
        }
        watchSilence()
    }

    func stopTestTone() {
        testTone.stop()
        isTestTonePlaying = false
    }

    // MARK: Readings

    private func handle(_ reading: PitchDetector.Reading?, force: Bool = false) {
        guard force || (!isTestTonePlaying && Date.now >= ignoreUntil) else { return }
        guard let reading, reading.clarity > 0.85, !notes.isEmpty else { return }
        lastSignal = .now
        recent.append(reading.frequency)
        if recent.count > 5 { recent.removeFirst() }
        let frequency = recent.sorted()[recent.count / 2]

        let target: Int
        if auto || activeString == nil {
            target = nearestString(to: frequency)
            if target != activeString {
                activeString = target
                inTuneSince = nil
            }
        } else {
            target = activeString ?? 0
        }
        heardMIDI = PitchMath.nearest(to: frequency, a4: a4).midi
        let raw = PitchMath.cents(from: PitchMath.frequency(midi: notes[target], a4: a4), to: frequency)
        let clamped = min(Self.range, max(-Self.range, raw))
        cents = hasSignal ? cents + (clamped - cents) * 0.35 : clamped
        hasSignal = true
        settle(raw: raw, string: target)
    }

    private func settle(raw: Double, string: Int) {
        guard abs(raw) <= Self.tolerance else {
            inTuneSince = nil
            isInTune = false
            return
        }
        let since = inTuneSince ?? .now
        inTuneSince = since
        guard !isInTune, Date.now.timeIntervalSince(since) >= Self.settleTime else { return }
        isInTune = true
        inTuneEvents += 1
        let wasAllTuned = allTuned
        tunedStrings.insert(string)
        if allTuned, !wasAllTuned { allTunedEvents += 1 }
    }

    private func nearestString(to frequency: Double) -> Int {
        notes.indices.min { lhs, rhs in
            abs(PitchMath.cents(from: PitchMath.frequency(midi: notes[lhs], a4: a4), to: frequency))
                < abs(PitchMath.cents(from: PitchMath.frequency(midi: notes[rhs], a4: a4), to: frequency))
        } ?? 0
    }

    private func resetReading() {
        recent = []
        hasSignal = false
        isInTune = false
        inTuneSince = nil
        heardMIDI = nil
        cents = 0
    }

    /// Drops the reading back to "Pluck a string" after a moment of silence.
    private func watchSilence() {
        guard silenceTask == nil else { return }
        silenceTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(200))
                guard let self else { return }
                if self.hasSignal, Date.now.timeIntervalSince(self.lastSignal) > Self.silenceTimeout {
                    self.resetReading()
                }
            }
        }
    }
}
