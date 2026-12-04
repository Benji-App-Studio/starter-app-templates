import Foundation

/// The free-text note of a workout, kept in UserDefaults under the workout's start time (the
/// SwiftData model has no notes field). Written as you type, shown on the saved workout.
enum WorkoutNotes {
    static func text(for workout: Workout, defaults: UserDefaults = .standard) -> String {
        defaults.string(forKey: key(workout)) ?? ""
    }

    static func set(_ text: String, for workout: Workout, defaults: UserDefaults = .standard) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            defaults.removeObject(forKey: key(workout))
        } else {
            defaults.set(text, forKey: key(workout))
        }
    }

    static func remove(for workout: Workout, defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: key(workout))
    }

    private static func key(_ workout: Workout) -> String {
        "workout.notes.\(Int(workout.startedAt.timeIntervalSince1970 * 1000))"
    }
}
