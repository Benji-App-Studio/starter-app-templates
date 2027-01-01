import Foundation

/// One budget period: a day, week, fortnight, month (from the chosen start day) or year.
/// `end` is exclusive. Foundation only, so it can be reasoned about without any view.
struct Period: Hashable {
    let frequency: BudgetFrequency
    let start: Date
    let end: Date

    struct Rules: Hashable {
        var monthStartDay = 1
        /// 1 = Sunday … 7 = Saturday, as `Calendar.firstWeekday`.
        var firstWeekday = 1
        /// Two-week periods count from a fixed Monday. On, they start one week later, to fit a payday.
        var shiftsFortnight = false
    }

    static func containing(_ date: Date, frequency: BudgetFrequency, rules: Rules, calendar base: Calendar = .current) -> Period {
        var calendar = base
        calendar.firstWeekday = rules.firstWeekday
        let day = calendar.startOfDay(for: date)
        /// The start of a day that lies some time later. In some places a day does not begin at 0:00 when
        /// the clock changes, so an added day has to be rounded.
        func after(_ start: Date, _ component: Calendar.Component, _ value: Int) -> Date {
            calendar.startOfDay(for: calendar.date(byAdding: component, value: value, to: start) ?? start)
        }
        let start: Date
        let end: Date
        switch frequency {
        case .day:
            start = day
            end = after(start, .day, 1)
        case .week:
            start = calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? day
            end = after(start, .day, 7)
        case .fortnight:
            let week = calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? day
            let anchor = calendar.dateInterval(of: .weekOfYear, for: Self.fortnightAnchor)?.start ?? Self.fortnightAnchor
            let weeks = calendar.dateComponents([.day], from: anchor, to: week).day.map { Int((Double($0) / 7).rounded()) } ?? 0
            let offset = weeks - Self.mod(weeks + (rules.shiftsFortnight ? 1 : 0), 2)
            start = after(anchor, .day, offset * 7)
            end = after(start, .day, 14)
        case .month:
            let startDay = min(max(rules.monthStartDay, 1), 28)
            var parts = calendar.dateComponents([.year, .month, .day], from: day)
            if (parts.day ?? 1) < startDay {
                parts.month = (parts.month ?? 1) - 1
            }
            parts.day = startDay
            start = calendar.startOfDay(for: calendar.date(from: parts) ?? day)
            end = after(start, .month, 1)
        case .year:
            start = calendar.dateInterval(of: .year, for: day)?.start ?? day
            end = after(start, .year, 1)
        }
        return Period(frequency: frequency, start: start, end: end)
    }

    /// The period `count` steps away (negative goes back).
    func shifted(by count: Int, rules: Rules, calendar: Calendar = .current) -> Period {
        guard count != 0 else { return self }
        let component: Calendar.Component
        let value: Int
        switch frequency {
        case .day: (component, value) = (.day, count)
        case .week: (component, value) = (.day, count * 7)
        case .fortnight: (component, value) = (.day, count * 14)
        case .month: (component, value) = (.month, count)
        case .year: (component, value) = (.year, count)
        }
        let moved = calendar.date(byAdding: component, value: value, to: start) ?? start
        return Period.containing(moved, frequency: frequency, rules: rules, calendar: calendar)
    }

    func contains(_ date: Date) -> Bool {
        date >= start && date < end
    }

    /// Every day in the period, for the calendar grid.
    func days(calendar: Calendar = .current) -> [Date] {
        var result: [Date] = []
        var day = start
        while day < end {
            result.append(day)
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = calendar.startOfDay(for: next)
        }
        return result
    }

    /// The last day that belongs to the period.
    var lastDay: Date { Calendar.current.date(byAdding: .day, value: -1, to: end) ?? start }

    /// Days from `date` to the end, that day included. 0 when the period does not contain it.
    func daysLeft(from date: Date, calendar: Calendar = .current) -> Int {
        guard contains(date) else { return 0 }
        let today = calendar.startOfDay(for: date)
        return days(calendar: calendar).count { $0 >= today }
    }

    /// "August", "August 2025" in another year, "Aug 23 – Aug 29", "Tue, Aug 25" or "2026".
    func title(now: Date = .now) -> String {
        let last = lastDay
        switch frequency {
        case .day:
            return start.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        case .week, .fortnight:
            return Self.span(start, last)
        case .month:
            guard Calendar.current.component(.day, from: start) == 1 else { return Self.span(start, last) }
            return Calendar.current.isDate(start, equalTo: now, toGranularity: .year)
                ? start.formatted(.dateTime.month(.wide))
                : start.formatted(.dateTime.month(.wide).year())
        case .year:
            return start.formatted(.dateTime.year())
        }
    }

    private static func span(_ first: Date, _ last: Date) -> String {
        "\(first.formatted(.dateTime.month(.abbreviated).day())) – \(last.formatted(.dateTime.month(.abbreviated).day()))"
    }

    /// A fixed Monday all fortnights count from, so the same two weeks always pair up.
    private static let fortnightAnchor = Date(timeIntervalSince1970: 1_704_067_200)

    private static func mod(_ value: Int, _ divisor: Int) -> Int {
        ((value % divisor) + divisor) % divisor
    }
}
