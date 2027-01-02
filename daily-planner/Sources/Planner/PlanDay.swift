import Foundation

/// Calendar math for planning days. A day is always the start of a calendar day.
nonisolated enum PlanDay {
    /// Always the same kind of calendar. A phone can be set to another one, for example the Buddhist
    /// calendar with the year 2569, and saved days must not change with that setting.
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        calendar.locale = .current
        return calendar
    }

    static func start(_ date: Date) -> Date { calendar.startOfDay(for: date) }

    /// The planning day `now` belongs to. Someone who goes to bed at 1 AM is still in yesterday's day
    /// at half past midnight. `bed` is minutes from the start of the day and may pass 1440.
    static func current(at now: Date, bed: Int) -> Date {
        minuteOfDay(now) < bed - 1440 ? adding(-1, to: now) : start(now)
    }

    static func adding(_ days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: start(date)).map(start) ?? date
    }

    /// Whole days from `first` to `second`.
    static func distance(from first: Date, to second: Date) -> Int {
        calendar.dateComponents([.day], from: start(first), to: start(second)).day ?? 0
    }

    /// A stable key for a calendar day: "2026-12-05". Keys sort in date order.
    static func key(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    /// The start of the calendar day a key names, in the phone's time zone of now.
    static func date(key: String) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        // Noon exists on every day in every time zone; midnight does not.
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12)).map(start)
    }

    /// The seven days of the week holding `date`, starting on `firstWeekday` (1 Sunday, 2 Monday).
    static func week(containing date: Date, firstWeekday: Int) -> [Date] {
        let weekday = calendar.component(.weekday, from: date)
        let first = adding(-((weekday - firstWeekday + 7) % 7), to: date)
        return (0..<7).map { adding($0, to: first) }
    }

    /// Every cell of a month grid: leading blanks are nil.
    static func monthGrid(for date: Date, firstWeekday: Int) -> [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return [] }
        let lead = (calendar.component(.weekday, from: interval.start) - firstWeekday + 7) % 7
        let count = calendar.range(of: .day, in: .month, for: date)?.count ?? 30
        return Array(repeating: nil, count: lead) + (0..<count).map { Optional(adding($0, to: interval.start)) }
    }

    /// Minutes on the clock since midnight.
    static func minuteOfDay(_ date: Date) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    /// Minutes of `now` counted from planning day `day`; past midnight it goes on after 1440.
    static func minute(of now: Date, on day: Date) -> Int {
        distance(from: day, to: now) * 1440 + minuteOfDay(now)
    }

    /// Puts a clock time on the line: 12:30 AM belongs to the end of the day for someone who goes to
    /// bed at 1 AM.
    static func lineMinute(_ clock: Int, bed: Int) -> Int {
        clock < bed - 1440 ? clock + 1440 : clock
    }

    /// The date of `minute` on planning day `day`. It reads the clock, so a day with a change to
    /// summer time keeps 9:00 at 9:00. Minutes past 1440 land on the next morning.
    static func date(day: Date, minute: Int) -> Date {
        let shift = Int((Double(minute) / 1440).rounded(.down))
        let rest = minute - shift * 1440
        let base = adding(shift, to: day)
        return calendar.date(bySettingHour: rest / 60, minute: rest % 60, second: 0, of: base) ?? base
    }

    /// One-letter weekday names in display order.
    static func weekdaySymbols(firstWeekday: Int) -> [String] {
        let symbols = calendar.veryShortWeekdaySymbols
        return (0..<7).map { symbols[(firstWeekday - 1 + $0) % 7] }
    }
}
