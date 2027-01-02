import Foundation

/// Calendar arithmetic for days in a row, the shelf and the usual start.
nonisolated enum FastCalendar {
    /// The local calendar day as a plain integer, so consecutive days differ by one even across
    /// daylight-saving changes. The day's year, month and day are read in the user's calendar and
    /// counted on a fixed UTC calendar, so the number changes at local midnight, never in between.
    static func dayNumber(_ date: Date, calendar: Calendar = .current) -> Int {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let noon = DateComponents(year: parts.year, month: parts.month, day: parts.day, hour: 12)
        guard let fixed = utcCalendar.date(from: noon) else { return 0 }
        return Int((fixed.timeIntervalSinceReferenceDate / 86_400).rounded(.down))
    }

    /// Noon of a day number, in the time zone of the phone.
    static func date(ofDay number: Int, calendar: Calendar = .current) -> Date {
        let fixed = Date(timeIntervalSinceReferenceDate: (Double(number) + 0.5) * 86_400)
        let parts = utcCalendar.dateComponents([.year, .month, .day], from: fixed)
        return calendar.date(from: DateComponents(year: parts.year, month: parts.month, day: parts.day, hour: 12)) ?? fixed
    }

    private static let utcCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }()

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
