import Foundation
import Observation

/// The person's preferences, kept in UserDefaults. Drinks live in SwiftData.
@Observable
final class HydrationSettings {
    var unit: VolumeUnit { didSet { defaults.set(unit.rawValue, forKey: Keys.unit) } }
    var weightUnit: WeightUnit { didSet { defaults.set(weightUnit.rawValue, forKey: Keys.weightUnit) } }
    /// The person's own number; nil means the one worked out from the answers.
    var customGoalMl: Int? { didSet { defaults.set(customGoalMl, forKey: Keys.customGoal) } }
    var remindersEnabled: Bool { didSet { defaults.set(remindersEnabled, forKey: Keys.reminders) } }
    /// Smart reminders skip a slot when a drink was logged within one interval before it.
    var smartReminders: Bool { didSet { defaults.set(smartReminders, forKey: Keys.smart) } }
    /// First and last reminder, as minutes after midnight.
    var reminderStart: Int { didSet { defaults.set(reminderStart, forKey: Keys.start) } }
    var reminderEnd: Int { didSet { defaults.set(reminderEnd, forKey: Keys.end) } }
    var reminderInterval: Int { didSet { defaults.set(reminderInterval, forKey: Keys.interval) } }
    /// Weekdays reminders fire on, 1 = Sunday … 7 = Saturday.
    var reminderDays: Set<Int> { didSet { defaults.set(Array(reminderDays), forKey: Keys.days) } }
    /// The moving water. Off keeps everything still.
    var animations: Bool { didSet { defaults.set(animations, forKey: Keys.animations) } }
    var haptics: Bool { didSet { defaults.set(haptics, forKey: Keys.haptics) } }

    /// The same two times as dates, for the time pickers.
    var startTime: Date {
        get { ReminderSchedule.date(reminderStart) }
        set { reminderStart = ReminderSchedule.minutes(of: newValue) }
    }
    var endTime: Date {
        get { ReminderSchedule.date(reminderEnd) }
        set { reminderEnd = ReminderSchedule.minutes(of: newValue) }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        unit = VolumeUnit(rawValue: defaults.string(forKey: Keys.unit) ?? "") ?? Defaults.unit
        weightUnit = WeightUnit(rawValue: defaults.string(forKey: Keys.weightUnit) ?? "") ?? .kg
        customGoalMl = defaults.object(forKey: Keys.customGoal) as? Int
        remindersEnabled = defaults.bool(forKey: Keys.reminders)
        smartReminders = defaults.object(forKey: Keys.smart) as? Bool ?? true
        reminderStart = defaults.object(forKey: Keys.start) as? Int ?? Defaults.start
        reminderEnd = defaults.object(forKey: Keys.end) as? Int ?? Defaults.end
        reminderInterval = defaults.object(forKey: Keys.interval) as? Int ?? Defaults.interval
        reminderDays = Set(defaults.array(forKey: Keys.days) as? [Int] ?? Array(1...7))
        animations = defaults.object(forKey: Keys.animations) as? Bool ?? true
        haptics = defaults.object(forKey: Keys.haptics) as? Bool ?? true
    }

    /// The goal in force: the person's own number, else the one from the answers.
    func goalMl(answers: [String: String]) -> Int {
        customGoalMl ?? GoalMath.recommendedGoalMl(GoalAnswers(answers))
    }

    var schedule: ReminderSchedule {
        ReminderSchedule(start: reminderStart, end: reminderEnd, interval: reminderInterval,
                         days: reminderDays, smart: smartReminders)
    }

    var reminderState: ReminderState {
        ReminderState(enabled: remindersEnabled, schedule: schedule)
    }

    func reset() {
        unit = Defaults.unit
        weightUnit = .kg
        customGoalMl = nil
        remindersEnabled = false
        smartReminders = true
        reminderStart = Defaults.start
        reminderEnd = Defaults.end
        reminderInterval = Defaults.interval
        reminderDays = Set(1...7)
        animations = true
        haptics = true
    }

    private enum Defaults {
        static let unit = VolumeUnit.ml
        static let start = 8 * 60
        static let end = 22 * 60
        static let interval = 120
    }

    private enum Keys {
        static let unit = "hydration.unit"
        static let weightUnit = "hydration.weightUnit"
        static let customGoal = "hydration.customGoal"
        static let reminders = "hydration.reminders"
        static let smart = "hydration.smart"
        static let start = "hydration.reminderStartMinutes"
        static let end = "hydration.reminderEndMinutes"
        static let interval = "hydration.reminderInterval"
        static let days = "hydration.reminderDays"
        static let animations = "hydration.animations"
        static let haptics = "hydration.haptics"
    }
}
