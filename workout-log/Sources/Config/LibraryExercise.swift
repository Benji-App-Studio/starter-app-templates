import Foundation

/// A built-in exercise. The id is a stable slug that starter routines and logged sets refer to.
struct LibraryExercise: Sendable {
    let id: String
    let name: String
    let muscle: MuscleGroup
    /// Everything it takes; empty for a move that needs only the floor.
    var needs: Set<Gear> = []

    /// Logged by reps alone.
    var isBodyweight: Bool { !needs.contains(where: \.isLoad) }
}
