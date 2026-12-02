import Foundation

/// One exercise's rows in the live table.
struct ExerciseGroup: Identifiable {
    let position: Int
    let exerciseID: String
    let sets: [WorkoutSet]

    var id: Int { position }

    static func group(_ sets: [WorkoutSet]) -> [ExerciseGroup] {
        Dictionary(grouping: sets, by: \.exercisePosition)
            .map { position, rows in
                ExerciseGroup(position: position, exerciseID: rows[0].exerciseID, sets: rows.sorted { $0.setNumber < $1.setNumber })
            }
            .sorted { $0.position < $1.position }
    }
}
