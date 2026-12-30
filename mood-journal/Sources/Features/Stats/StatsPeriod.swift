import Foundation

/// The span Stats shows, and how to step it back and forward.
enum StatsPeriod: String, CaseIterable, Identifiable {
    case week, month, year

    var id: String { rawValue }
    var title: String { rawValue.capitalized }

    private var component: Calendar.Component {
        switch self {
        case .week: .weekOfYear
        case .month: .month
        case .year: .year
        }
    }

    /// The interval containing `date`.
    func interval(containing date: Date) -> DateInterval {
        DayMath.calendar.dateInterval(of: component, for: date) ?? DateInterval(start: date, duration: 86_400)
    }

    /// A period ends where the next one starts: midnight belongs to the new day only.
    func contains(_ date: Date, in interval: DateInterval) -> Bool {
        date >= interval.start && date < interval.end
    }

    func shift(_ date: Date, by steps: Int) -> Date {
        DayMath.calendar.date(byAdding: component, value: steps, to: date) ?? date
    }

    func label(_ interval: DateInterval) -> String {
        let end = interval.end.addingTimeInterval(-1)
        switch self {
        case .week:
            return "\(interval.start.formatted(.dateTime.day().month(.abbreviated))) – \(end.formatted(.dateTime.day().month(.abbreviated).year()))"
        case .month:
            return interval.start.formatted(.dateTime.month(.wide).year())
        case .year:
            return interval.start.formatted(.dateTime.year())
        }
    }
}
