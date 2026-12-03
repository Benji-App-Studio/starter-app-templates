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
    }

    static func containing(_ date: Date, frequency: BudgetFrequency, rules: Rules, calendar base: Calendar = .current) -> Period {
        var calendar = base
        calendar.firstWeekday = rules.firstWeekday
        let day = calendar.startOfDay(for: date)
        let start: Date
        let end: Date
        switch frequency {
        case .day:
            start = day
            end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        case .week:
            start = calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? day
            end = calendar.date(byAdding: .day, value: 7, to: start) ?? start
        case .fortnight:
            let week = calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? day
            let anchor = calendar.dateInterval(of: .weekOfYear, for: Self.fortnightAnchor)?.start ?? Self.fortnightAnchor
            let weeks = calendar.dateComponents([.day], from: anchor, to: week).day.map { Int(floor(Double($0) / 7)) } ?? 0
            let offset = weeks - Self.mod(weeks, 2)
            start = calendar.date(byAdding: .day, value: offset * 7, to: anchor) ?? week
            end = calendar.date(byAdding: .day, value: 14, to: start) ?? start
        case .month:
            let startDay = min(max(rules.monthStartDay, 1), 28)
            var parts = calendar.dateComponents([.year, .month, .day], from: day)
            if (parts.day ?? 1) < startDay {
                parts.month = (parts.month ?? 1) - 1
            }
            parts.day = startDay
            start = calendar.date(from: parts) ?? day
            end = calendar.date(byAdding: .month, value: 1, to: start) ?? start
        case .year:
            start = calendar.dateInterval(of: .year, for: day)?.start ?? day
            end = calendar.date(byAdding: .year, value: 1, to: start) ?? start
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
            day = next
        }
        return result
    }

    /// "AUGUST 2026", "AUG 23 – AUG 29", "TUE, AUG 25" or "2026", in capitals like the navigator shows it.
    var title: String {
        let last = Calendar.current.date(byAdding: .day, value: -1, to: end) ?? start
        let text: String
        switch frequency {
        case .day:
            text = start.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        case .week, .fortnight:
            text = "\(start.formatted(.dateTime.month(.abbreviated).day())) – \(last.formatted(.dateTime.month(.abbreviated).day()))"
        case .month:
            let startsOnFirst = Calendar.current.component(.day, from: start) == 1
            text = startsOnFirst
                ? start.formatted(.dateTime.month(.wide).year())
                : "\(start.formatted(.dateTime.month(.abbreviated).day())) – \(last.formatted(.dateTime.month(.abbreviated).day()))"
        case .year:
            text = start.formatted(.dateTime.year())
        }
        return text.uppercased()
    }

    /// A fixed Monday all fortnights count from, so the same two weeks always pair up.
    private static let fortnightAnchor = Date(timeIntervalSince1970: 1_704_067_200)

    private static func mod(_ value: Int, _ divisor: Int) -> Int {
        ((value % divisor) + divisor) % divisor
    }
}
