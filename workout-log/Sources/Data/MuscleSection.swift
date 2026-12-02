import Foundation

/// One muscle group's exercises in the picker.
struct MuscleSection: Identifiable {
    let muscle: MuscleGroup
    let exercises: [ExerciseInfo]

    var id: MuscleGroup { muscle }
}
