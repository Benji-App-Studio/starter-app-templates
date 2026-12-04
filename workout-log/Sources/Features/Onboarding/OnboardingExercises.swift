import Foundation

/// Names for the starter plan's exercises, for the previews in onboarding.
enum OnboardingExercises {
    static func name(_ id: String) -> String {
        ExerciseLibrary.all.first { $0.id == id }?.name ?? id
    }

    /// The first routine of the plan for this experience, with its exercise names.
    static func firstRoutine(_ plan: StarterPlan) -> (name: String, exercises: [(name: String, sets: Int)]) {
        guard let routine = plan.routines.first else { return ("", []) }
        return (routine.name, routine.entries.map { (name($0.exerciseID), $0.targetSets) })
    }
}
