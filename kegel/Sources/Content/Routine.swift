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

    var durationText: String {
        Duration.seconds(totalSeconds).formatted(.units(allowed: [.minutes, .seconds], width: .abbreviated))
    }
}
