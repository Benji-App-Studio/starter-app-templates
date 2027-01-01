import Foundation

/// A time of day for reminders, stored as hour and minute (24 h).
nonisolated struct ClockTime: Codable, Hashable, Sendable {
    var hour: Int
    var minute: Int

    /// What a reminder starts with before someone picks a time.
    static let usual = ClockTime(hour: 9, minute: 0)

    init(hour: Int, minute: Int) {
        self.hour = hour
        self.minute = minute
    }

    /// The time shown by a `DatePicker` value.
    init(date: Date, calendar: Calendar = .current) {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        self.init(hour: parts.hour ?? 0, minute: parts.minute ?? 0)
    }

    /// Today at this time, for a `DatePicker`.
    func date(calendar: Calendar = .current) -> Date {
        calendar.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now
    }

    /// "6:30 PM" in the device's clock format.
    var formatted: String {
        date().formatted(date: .omitted, time: .shortened)
    }
}
