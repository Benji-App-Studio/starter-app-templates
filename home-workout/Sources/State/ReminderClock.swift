import Foundation

/// Converts between minutes after midnight and a `Date` today, for time pickers.
enum ReminderClock {
    static func date(from minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }

    static func minutes(from date: Date) -> Int {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    static func label(_ minutes: Int) -> String {
        date(from: minutes).formatted(date: .omitted, time: .shortened)
    }
}
