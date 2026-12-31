import Foundation
import SwiftData

/// A saved list of exercises and target sets the user repeats.
@Model
final class Routine {
    var name: String
    var createdAt: Date
    /// Explicit order, so routines written together keep the order they were written in.
    var order: Int
    @Relationship(deleteRule: .cascade, inverse: \RoutineEntry.routine)
    var entries: [RoutineEntry] = []
    /// Workouts started from this routine. They stay in history when the routine is deleted.
    @Relationship(deleteRule: .nullify, inverse: \Workout.routine)
    var workouts: [Workout] = []

    init(name: String, order: Int, createdAt: Date = .now) {
        self.name = name
        self.order = order
        self.createdAt = createdAt
    }

    /// Entries in the order they are done.
    var orderedEntries: [RoutineEntry] {
        entries.sorted { $0.position < $1.position }
    }

    var setCount: Int {
        entries.reduce(0) { $0 + $1.targetSets }
    }

    /// About how long it takes with this rest between sets.
    func minutes(rest: Int) -> Int {
        SessionLength.minutes(sets: setCount, exercises: entries.count, rest: rest)
    }

    /// Start of the last finished workout from this routine.
    var lastPerformedAt: Date? {
        workouts.filter { $0.finishedAt != nil }.map(\.startedAt).max()
    }
}
