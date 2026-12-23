import Foundation

/// The local reminders. All scheduled on the phone; nothing is sent anywhere.
struct ReminderSettings: Equatable {
    /// A daily nudge to fill in the diary, even on good days.
    var dailyOn = false
    var hour = 20
    var minute = 0
    /// "How did it work?" about two hours after each medication.
    var followUpsOn = true
    /// A nudge every few hours while a record is still open, so it gets closed.
    var ongoingOn = true

    private enum Keys {
        static let dailyOn = "reminders.dailyOn"
        static let hour = "reminders.hour"
        static let minute = "reminders.minute"
        static let followUpsOn = "reminders.followUpsOn"
        static let ongoingOn = "reminders.ongoingOn"
    }

    init() {}

    init(defaults: UserDefaults) {
        dailyOn = defaults.bool(forKey: Keys.dailyOn)
        hour = defaults.object(forKey: Keys.hour) as? Int ?? 20
        minute = defaults.object(forKey: Keys.minute) as? Int ?? 0
        followUpsOn = defaults.object(forKey: Keys.followUpsOn) as? Bool ?? true
        ongoingOn = defaults.object(forKey: Keys.ongoingOn) as? Bool ?? true
    }

    func save(to defaults: UserDefaults) {
        defaults.set(dailyOn, forKey: Keys.dailyOn)
        defaults.set(hour, forKey: Keys.hour)
        defaults.set(minute, forKey: Keys.minute)
        defaults.set(followUpsOn, forKey: Keys.followUpsOn)
        defaults.set(ongoingOn, forKey: Keys.ongoingOn)
    }

    var time: Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now
    }

    mutating func setTime(_ date: Date) {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        hour = parts.hour ?? 20
        minute = parts.minute ?? 0
    }
}
