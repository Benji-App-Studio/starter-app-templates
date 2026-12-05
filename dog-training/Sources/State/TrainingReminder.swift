import Foundation

/// The daily training reminder set up after the paywall ("Stay on track!") and in Settings: on or
/// off, a time and the days of the week it fires.
nonisolated struct TrainingReminder: Equatable, Sendable {
    var isOn = false
    var hour = 18
    var minute = 0
    /// Calendar weekdays, 1 is Sunday.
    var weekdays: Set<Int> = Set(1...7)

    init() {}

    init(defaults: UserDefaults) {
        isOn = defaults.bool(forKey: Keys.isOn)
        hour = defaults.object(forKey: Keys.hour) as? Int ?? 18
        minute = defaults.object(forKey: Keys.minute) as? Int ?? 0
        if let days = defaults.array(forKey: Keys.weekdays) as? [Int] { weekdays = Set(days) }
    }

    func save(to defaults: UserDefaults) {
        defaults.set(isOn, forKey: Keys.isOn)
        defaults.set(hour, forKey: Keys.hour)
        defaults.set(minute, forKey: Keys.minute)
        defaults.set(Array(weekdays).sorted(), forKey: Keys.weekdays)
    }

    /// The reminder time today, for a `DatePicker`.
    var time: Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now
    }

    mutating func setTime(_ date: Date) {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        hour = parts.hour ?? 18
        minute = parts.minute ?? 0
    }

    private enum Keys {
        static let isOn = "reminder.isOn"
        static let hour = "reminder.hour"
        static let minute = "reminder.minute"
        static let weekdays = "reminder.weekdays"
    }
}
