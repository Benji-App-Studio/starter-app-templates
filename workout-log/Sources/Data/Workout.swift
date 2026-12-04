import Foundation
import SwiftData

/// One session. Unfinished while `finishedAt` is nil; at most one is open at a time.
@Model
final class Workout {
    var name: String
    var startedAt: Date
    var finishedAt: Date?
    var routine: Routine?
    /// Free-text note typed in the logger.
    var notes: String = ""
    @Relationship(deleteRule: .cascade, inverse: \WorkoutSet.workout)
    var sets: [WorkoutSet] = []

    init(name: String, startedAt: Date = .now) {
        self.name = name
        self.startedAt = startedAt
    }

    /// Sets in table order: by exercise, then by set number.
    var orderedSets: [WorkoutSet] {
        sets.sorted { ($0.exercisePosition, $0.setNumber) < ($1.exercisePosition, $1.setNumber) }
    }

    var completedSets: [WorkoutSet] {
        orderedSets.filter(\.completed)
    }

    /// Kilograms lifted in checked sets: weight × reps.
    var volumeKg: Double {
        completedSets.reduce(0) { $0 + $1.volumeKg }
    }

    var exerciseCount: Int {
        Set(completedSets.map(\.exerciseID)).count
    }

    var recordCount: Int {
        sets.count(where: \.isPR)
    }

    var duration: TimeInterval {
        (finishedAt ?? .now).timeIntervalSince(startedAt)
    }
}
