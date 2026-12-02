import Foundation
import Observation

/// The person's hydration preferences, kept in UserDefaults. Drinks live in SwiftData.
@Observable
final class HydrationSettings {
    var unit: VolumeUnit { didSet { defaults.set(unit.rawValue, forKey: Keys.unit) } }
    /// A goal typed in Settings; nil means the recommendation from the onboarding answers.
    var customGoalMl: Int? { didSet { defaults.set(customGoalMl, forKey: Keys.customGoal) } }
    var remindersEnabled: Bool { didSet { defaults.set(remindersEnabled, forKey: Keys.reminders) } }
    /// First and last reminder, as hours of the day.
    var reminderStartHour: Int { didSet { defaults.set(reminderStartHour, forKey: Keys.start) } }
    var reminderEndHour: Int { didSet { defaults.set(reminderEndHour, forKey: Keys.end) } }
    var reminderIntervalMinutes: Int { didSet { defaults.set(reminderIntervalMinutes, forKey: Keys.interval) } }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        unit = VolumeUnit(rawValue: defaults.string(forKey: Keys.unit) ?? "") ?? Defaults.unit
        customGoalMl = defaults.object(forKey: Keys.customGoal) as? Int
        remindersEnabled = defaults.bool(forKey: Keys.reminders)
        reminderStartHour = defaults.object(forKey: Keys.start) as? Int ?? Defaults.startHour
        reminderEndHour = defaults.object(forKey: Keys.end) as? Int ?? Defaults.endHour
        reminderIntervalMinutes = defaults.object(forKey: Keys.interval) as? Int ?? Defaults.intervalMinutes
    }

    /// The goal in force: a custom value from Settings, else the onboarding recommendation.
    func goalMl(answers: [String: String]) -> Int {
        customGoalMl ?? GoalMath.recommendedGoalMl(answers: answers)
    }

    var schedule: ReminderSchedule {
        ReminderSchedule(
            startHour: reminderStartHour,
            endHour: reminderEndHour,
            intervalMinutes: reminderIntervalMinutes
        )
    }

    /// Everything the scheduled notifications depend on; the root view re-schedules when it changes.
    var reminderState: ReminderState {
        ReminderState(enabled: remindersEnabled, schedule: schedule)
    }

    /// Back to the defaults. Used by "Reset app" in Settings.
    func reset() {
        unit = Defaults.unit
        customGoalMl = nil
        remindersEnabled = false
        reminderStartHour = Defaults.startHour
        reminderEndHour = Defaults.endHour
        reminderIntervalMinutes = Defaults.intervalMinutes
    }

    private enum Defaults {
        static let unit = VolumeUnit.ml
        static let startHour = 8
        static let endHour = 22
        static let intervalMinutes = 120
    }

    private enum Keys {
        static let unit = "hydration.unit"
        static let customGoal = "hydration.customGoal"
        static let reminders = "hydration.reminders"
        static let start = "hydration.reminderStart"
        static let end = "hydration.reminderEnd"
        static let interval = "hydration.reminderInterval"
    }
}
