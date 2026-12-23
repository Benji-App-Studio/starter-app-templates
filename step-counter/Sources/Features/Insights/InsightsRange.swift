import Foundation

/// The span the Insights chart covers.
enum InsightsRange: String, CaseIterable, Identifiable {
    case day, week, month, year

    var id: String { rawValue }

    var letter: String {
        switch self {
        case .day: "D"
        case .week: "W"
        case .month: "M"
        case .year: "Y"
        }
    }

    /// The period in a sentence: "this week", "the month before".
    var noun: String {
        switch self {
        case .day: "day"
        case .week: "week"
        case .month: "month"
        case .year: "year"
        }
    }

    var component: Calendar.Component {
        switch self {
        case .day: .day
        case .week: .weekOfYear
        case .month: .month
        case .year: .year
        }
    }

    /// The span of one bar.
    var bucket: Calendar.Component {
        switch self {
        case .day: .hour
        case .week, .month: .day
        case .year: .month
        }
    }

    /// The period `offset` steps back from the one holding today.
    func interval(offset: Int, calendar: Calendar, today: Date = .now) -> DateInterval {
        let anchor = calendar.date(byAdding: component, value: offset, to: today) ?? today
        return calendar.dateInterval(of: component, for: anchor) ?? DateInterval(start: anchor, duration: 86_400)
    }

    func title(for interval: DateInterval, offset: Int) -> String {
        switch self {
        case .day:
            if offset == 0 { return "Today" }
            if offset == -1 { return "Yesterday" }
            return interval.start.formatted(.dateTime.weekday(.wide).day().month())
        case .week:
            if offset == 0 { return "This week" }
            let end = interval.end.addingTimeInterval(-1)
            return "\(interval.start.formatted(.dateTime.day().month())) – \(end.formatted(.dateTime.day().month()))"
        case .month:
            return offset == 0 ? "This month" : interval.start.formatted(.dateTime.month(.wide).year())
        case .year:
            return offset == 0 ? "This year" : interval.start.formatted(.dateTime.year())
        }
    }
}
