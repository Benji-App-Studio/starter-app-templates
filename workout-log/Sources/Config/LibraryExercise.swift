import Foundation

/// A built-in exercise. The id is a stable slug that starter routines and logged sets refer to.
struct LibraryExercise: Sendable {
    let id: String
    let name: String
    let muscle: MuscleGroup
}
