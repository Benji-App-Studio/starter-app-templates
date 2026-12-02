import Foundation
import SwiftData

/// An exercise the user created in the picker. Built-in exercises live in `ExerciseLibrary`.
@Model
final class CustomExercise {
    /// Stable id stored in routines and sets, e.g. "custom-1764600000".
    var slug: String
    var name: String
    var muscleRaw: String
    var createdAt: Date

    init(name: String, muscle: MuscleGroup, createdAt: Date = .now) {
        self.name = name
        muscleRaw = muscle.rawValue
        self.createdAt = createdAt
        slug = "custom-\(Int(createdAt.timeIntervalSince1970 * 1000))"
    }

    var muscle: MuscleGroup {
        MuscleGroup(rawValue: muscleRaw) ?? .core
    }
}
