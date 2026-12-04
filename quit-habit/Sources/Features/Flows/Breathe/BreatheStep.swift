import Foundation

enum BreatheStep: Hashable {
    case list
    case detail(BreathingExercise)
    case session(BreathingExercise)
    case done(BreathingExercise)
}
