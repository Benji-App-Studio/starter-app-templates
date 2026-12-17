import Foundation

/// A playable routine: a Kegel session, the core routine or a breathing round.
struct Routine: Identifiable, Sendable {
    var id: String { "\(kind.rawValue)-\(slot)-\(level)" }
    let kind: RoutineKind
    let slot: Int
    let level: Int
    let title: String
    let phases: [Phase]

    var totalSeconds: Int {
        phases.reduce(0) { $0 + $1.seconds }
    }

    var reps: Int {
        phases.filter { $0.kind.countsAsRep }.count
    }

    /// The blocks of the routine in order, ready phase left out.
    var sets: [RoutineSet] { RoutineSet.sets(of: phases) }

    /// Rounded to the minute: "1 min", "4 min".
    var durationText: String {
        let minutes = max(1, Int((Double(totalSeconds) / 60).rounded()))
        return "\(minutes) min"
    }
}
