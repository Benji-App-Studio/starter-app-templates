import Foundation

/// Calendar arithmetic for streaks, the week chart and the "usual start" time.
enum FastCalendar {
    /// The local calendar day as a plain integer, so consecutive days differ by one even across
    /// daylight-saving changes.
    static func dayNumber(_ date: Date, calendar: Calendar = .current) -> Int {
        calendar.ordinality(of: .day, in: .era, for: date) ?? 0
    }

    /// Today at the given time, or tomorrow if that time has passed.
    static func nextOccurrence(hour: Int, minute: Int, after now: Date, calendar: Calendar = .current) -> Date {
        let today = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: now) ?? now
        return today > now ? today : calendar.date(byAdding: .day, value: 1, to: today) ?? today
    }

    /// The given time on the day of `date` (used to show "8:00 PM" for a stored hour and minute).
    static func time(hour: Int, minute: Int, on date: Date = .now, calendar: Calendar = .current) -> Date {
        calendar.date(bySettingHour: hour, minute: minute, second: 0, of: date) ?? date
    }
}
