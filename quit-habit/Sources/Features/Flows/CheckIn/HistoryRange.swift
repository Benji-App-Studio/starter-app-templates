import Foundation

enum HistoryRange: String, CaseIterable, Identifiable {
    case week, month, year

    var id: String { rawValue }
    var title: String { rawValue.capitalized }

    /// "in the last 7 days", after a number of check-ins.
    var phrase: String { "in the last \(days) days" }

    private var days: Int {
        switch self {
        case .week: 7
        case .month: 30
        case .year: 365
        }
    }

    /// Today is the last day of the period, so a week never shows the same weekday twice.
    func dates(now: Date = .now, calendar: Calendar = .current) -> ClosedRange<Date> {
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: 1 - days, to: today) ?? today
        return start...(calendar.date(byAdding: .day, value: 1, to: today) ?? now)
    }

    /// A year is drawn month by month, the rest day by day.
    var step: Calendar.Component { self == .year ? .month : .day }
}
