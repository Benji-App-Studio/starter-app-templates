import Foundation

/// Calendar helpers. Weeks run Monday to Sunday, as on the week ring.
enum DateMath {
    static var calendar: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    /// Monday 00:00 of the week containing `date`.
    static func startOfWeek(_ date: Date) -> Date {
        let day = startOfDay(date)
        return calendar.date(byAdding: .day, value: -weekdayIndex(day), to: day) ?? day
    }

    /// 0 = Monday … 6 = Sunday.
    static func weekdayIndex(_ date: Date) -> Int {
        (calendar.component(.weekday, from: date) + 5) % 7
    }

    /// Whole calendar days from `date` to `now` (0 = same day).
    static func daysAgo(_ date: Date, now: Date = .now) -> Int {
        calendar.dateComponents([.day], from: startOfDay(date), to: startOfDay(now)).day ?? 0
    }

    static func adding(days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date
    }
}
