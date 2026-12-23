import Foundation
import Observation

/// Listens during a lesson for the note or chord on the current card. A note counts when its exact
/// pitch is heard within a quarter tone; a chord counts when the loudest pitch is one of its notes.
@Observable
final class LessonListener {
    /// Goes up each time the target is heard; the player follows it.
    private(set) var heardEvents = 0
    private(set) var isListening = false
    /// The level of the last reading, 0 to 1, for the small meter.
    private(set) var level: Double = 0

    private let microphone = MicrophoneInput()
    private var targetMIDI: Int?
    private var targetClasses: Set<Int> = []
    private var a4 = 440.0
    private var hits = 0
    /// Readings are ignored until then, so "Hear it" from the speaker does not count as playing.
    private var ignoreUntil: Date = .distantPast

    func listen(for step: LessonStep, a4: Double) {
        self.a4 = a4
        hits = 0
        switch step.kind {
        case .read:
            targetMIDI = nil
            targetClasses = []
        case .note:
            targetMIDI = step.targetMIDI
            targetClasses = []
        case let .chord(name):
            targetMIDI = nil
            targetClasses = Set(ChordLibrary.chord(named: name).midiNotes.map { $0 % 12 })
        }
    }

    func ignoreSpeaker(for seconds: Double) {
        ignoreUntil = .now.addingTimeInterval(seconds)
    }

    func start() async {
        guard !isListening else { return }
        if MicrophoneInput.permission == .undetermined {
            guard await MicrophoneInput.requestPermission() else { return }
        }
        guard MicrophoneInput.permission == .granted else { return }
        do {
            try microphone.start { [weak self] reading in self?.handle(reading) }
            isListening = true
        } catch {
            isListening = false
        }
    }

    func stop() {
        microphone.stop()
        isListening = false
    }

    private func handle(_ reading: PitchDetector.Reading?) {
        level = min(1, (reading?.level ?? 0) * 20)
        guard Date.now >= ignoreUntil, let reading, reading.clarity > 0.85 else { return }
        let heard = PitchMath.nearest(to: reading.frequency, a4: a4)
        let matches: Bool
        if let targetMIDI {
            matches = heard.midi == targetMIDI && abs(heard.cents) < 50
        } else if !targetClasses.isEmpty {
            matches = targetClasses.contains(heard.midi % 12)
        } else {
            matches = false
        }
        guard matches else {
            hits = 0
            return
        }
        hits += 1
        // A few readings in a row, so a stray harmonic does not count.
        if hits == 3 { heardEvents += 1 }
    }
}
