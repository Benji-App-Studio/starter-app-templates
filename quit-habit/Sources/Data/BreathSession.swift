import Foundation
import SwiftData

/// A breathing exercise run to the end.
@Model
final class BreathSession {
    var date: Date
    var exercise: String
    var seconds: Int

    init(date: Date = .now, exercise: BreathingExercise, seconds: Int) {
        self.date = date
        self.exercise = exercise.rawValue
        self.seconds = seconds
    }

    var exerciseValue: BreathingExercise? { BreathingExercise(rawValue: exercise) }
}
