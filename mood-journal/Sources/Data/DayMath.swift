import Foundation

/// Calendar helpers shared by the routine, the streak and the charts.
enum DayMath {
    static var calendar: Calendar { Calendar.current }

    static func start(_ date: Date) -> Date { calendar.startOfDay(for: date) }

    static func add(days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date
    }

    /// The seven days of the week containing `date`, starting on the locale's first weekday.
    static func week(containing date: Date) -> [Date] {
        let day = start(date)
        let weekday = calendar.component(.weekday, from: day)
        let offset = (weekday - calendar.firstWeekday + 7) % 7
        let first = add(days: -offset, to: day)
        return (0..<7).map { add(days: $0, to: first) }
    }

    static func isSameDay(_ a: Date, _ b: Date) -> Bool { calendar.isDate(a, inSameDayAs: b) }
}
