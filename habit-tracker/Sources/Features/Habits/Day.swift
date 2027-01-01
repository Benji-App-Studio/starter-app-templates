import Foundation

/// One calendar day in the phone's time zone, counted from 1 January 1970. It is always a Gregorian
/// day, so the same log reads the same on a phone set to another calendar.
nonisolated struct Day: Hashable, Comparable, Identifiable, Sendable {
    let number: Int

    var id: Int { number }

    init(number: Int) {
        self.number = number
    }

    init(_ date: Date) {
        let parts = Self.calendar.dateComponents([.year, .month, .day], from: date)
        self.init(year: parts.year ?? 1970, month: parts.month ?? 1, day: parts.day ?? 1)
    }

    /// From a "YYYY-MM-DD" key, as the logs store it.
    init?(key: String) {
        let parts = key.split(separator: "-")
        guard parts.count == 3, let year = Int(parts[0]), let month = Int(parts[1]), let day = Int(parts[2]) else { return nil }
        self.init(year: year, month: month, day: day)
    }

    /// Days from a civil date, without a calendar: whole years in spans of 400 from a year that starts
    /// on 1 March, so a leap day is always the last day.
    private init(year: Int, month: Int, day: Int) {
        let shifted = month <= 2 ? year - 1 : year
        let era = (shifted >= 0 ? shifted : shifted - 399) / 400
        let yearOfEra = shifted - era * 400
        let dayOfYear = (153 * (month + (month > 2 ? -3 : 9)) + 2) / 5 + day - 1
        number = era * 146_097 + yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear - 719_468
    }

    static var today: Day { Day(.now) }

    /// Gregorian, in the phone's time zone, language and week start.
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = .current
        calendar.timeZone = .current
        calendar.firstWeekday = Calendar.current.firstWeekday
        return calendar
    }

    /// The first moment of the day.
    var start: Date {
        let noonUTC = Date(timeIntervalSince1970: Double(number) * 86_400 + 43_200)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = .gmt
        let parts = utc.dateComponents([.year, .month, .day], from: noonUTC)
        return Self.calendar.date(from: parts) ?? noonUTC
    }

    var key: String {
        let parts = Self.calendar.dateComponents([.year, .month, .day], from: start)
        let (month, day) = (parts.month ?? 1, parts.day ?? 1)
        return "\(parts.year ?? 1970)-\(month < 10 ? "0" : "")\(month)-\(day < 10 ? "0" : "")\(day)"
    }

    /// 0 = Sunday … 6 = Saturday, as the habits store it. The first of January 1970 was a Thursday.
    var weekday: Int { ((number + 4) % 7 + 7) % 7 }

    /// The day that starts this week, by the phone's region.
    var startOfWeek: Day { self - ((weekday - Weekdays.first + 7) % 7) }

    /// The first day of this month.
    var startOfMonth: Day { Day(Self.calendar.dateInterval(of: .month, for: start)?.start ?? start) }

    /// The first day of the month `months` away.
    func month(after months: Int) -> Day {
        Day(Self.calendar.date(byAdding: .month, value: months, to: startOfMonth.start) ?? start)
    }

    /// Days in this month.
    var daysInMonth: Int { month(after: 1) - startOfMonth }

    static func < (left: Day, right: Day) -> Bool { left.number < right.number }
    static func + (day: Day, days: Int) -> Day { Day(number: day.number + days) }
    static func - (day: Day, days: Int) -> Day { Day(number: day.number - days) }
    /// Whole days between two days.
    static func - (left: Day, right: Day) -> Int { left.number - right.number }
}
