import Foundation

/// The free-text note of a workout, stored on the workout itself. Whitespace-only notes are saved empty.
enum WorkoutNotes {
    static func text(for workout: Workout) -> String {
        workout.notes
    }

    static func set(_ text: String, for workout: Workout) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        workout.notes = trimmed.isEmpty ? "" : text
    }
}
