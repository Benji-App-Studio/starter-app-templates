import Foundation

/// The starter plan's exercises, for the previews in onboarding.
enum OnboardingExercises {
    /// The first routine of a plan, with the names and muscles of its exercises.
    static func firstRoutine(_ plan: StarterPlan) -> (name: String, exercises: [(name: String, muscle: MuscleGroup, sets: Int)]) {
        guard let routine = plan.routines.first else { return ("", []) }
        return (routine.name, routine.entries.compactMap { entry in
            ExerciseLibrary.byID[entry.exerciseID].map { ($0.name, $0.muscle, entry.targetSets) }
        })
    }
}
