import Foundation

/// One exercise of the routine up next, as the program card prints it: name, muscle, target sets
/// and the top set from the last time it was done.
struct ProgramLine: Identifiable {
    let id: Int
    let name: String
    let muscle: MuscleGroup
    let targetSets: Int
    /// The heaviest checked set last time, or the most reps when it had no weight; nil if never done.
    let lastTop: SetValues?

    static func lines(for routine: Routine, index: ExerciseIndex, workouts: [Workout]) -> [ProgramLine] {
        routine.orderedEntries.enumerated().map { offset, entry in
            let info = index.info(entry.exerciseID)
            let previous = RecordMath.previousSets(of: entry.exerciseID, in: workouts, excluding: nil)
            let top = previous.max { lhs, rhs in
                ((lhs.weightKg ?? 0), (lhs.reps ?? 0)) < ((rhs.weightKg ?? 0), (rhs.reps ?? 0))
            }
            return ProgramLine(id: offset, name: info.name, muscle: info.muscle, targetSets: entry.targetSets, lastTop: top)
        }
    }
}
