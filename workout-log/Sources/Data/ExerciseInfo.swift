import Foundation

/// What a screen needs to show an exercise, built-in or custom.
struct ExerciseInfo: Identifiable, Hashable {
    let id: String
    let name: String
    let muscle: MuscleGroup
    let isCustom: Bool
}
