import Foundation

/// The breathing patterns and session lengths on offer. Seconds per phase; the number of breaths
/// follows from the length, so every session ends on a full breath.
enum BreathingConfig {
    static let patterns = [
        BreathPattern(id: "even", title: "Even", caption: "In for 4, out for 4",
                      phases: [BreathPhase(kind: .breatheIn, seconds: 4), BreathPhase(kind: .breatheOut, seconds: 4)]),
        BreathPattern(id: "unwind", title: "Unwind", caption: "In for 4, out for 6",
                      phases: [BreathPhase(kind: .breatheIn, seconds: 4), BreathPhase(kind: .breatheOut, seconds: 6)]),
        BreathPattern(id: "box", title: "Box", caption: "In, hold, out, hold, 4 each",
                      phases: [BreathPhase(kind: .breatheIn, seconds: 4), BreathPhase(kind: .hold, seconds: 4),
                               BreathPhase(kind: .breatheOut, seconds: 4), BreathPhase(kind: .hold, seconds: 4)]),
    ]
    static let minutes = [1, 2, 3]
    static let comfort = "Breathe normally again if you feel dizzy."

    static func pattern(_ id: String) -> BreathPattern { patterns.first { $0.id == id } ?? patterns[0] }
}
