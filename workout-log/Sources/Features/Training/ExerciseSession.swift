import Foundation
import SwiftData

/// One finished workout's checked sets of a single exercise.
struct ExerciseSession: Identifiable {
    let workoutID: PersistentIdentifier
    let workoutName: String
    let startedAt: Date
    let sets: [LoggedSet]

    var id: PersistentIdentifier { workoutID }

    /// The heaviest weight in this session, for the top-set line.
    var topWeightKg: Double {
        sets.compactMap(\.weightKg).max() ?? 0
    }
}
