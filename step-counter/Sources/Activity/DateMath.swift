import Foundation

/// Calendar helpers shared by every screen, so weeks start on the same day everywhere.
enum DateMath {
    static func calendar(weekStartsMonday: Bool) -> Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = weekStartsMonday ? 2 : 1
        return calendar
    }

    static func startOfDay(_ date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }

    static func addDays(_ days: Int, to date: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: date) ?? date
    }

    /// Each day from `start` (inclusive) to `end` (exclusive).
    static func days(from start: Date, to end: Date) -> [Date] {
        var result: [Date] = []
        var day = startOfDay(start)
        while day < end {
            result.append(day)
            day = addDays(1, to: day)
        }
        return result
    }
}
