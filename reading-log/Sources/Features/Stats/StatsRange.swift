import Foundation

/// The span the Stats tab is showing. The last seven days are free; the longer spans are PRO.
enum StatsRange: String, CaseIterable, Identifiable {
    case week, month, year, all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .week: "Week"
        case .month: "Month"
        case .year: "Year"
        case .all: "All"
        }
    }

    var isFree: Bool { self == .week }

    /// Days in the span, or nil for everything.
    var days: Int? {
        switch self {
        case .week: 7
        case .month: 30
        case .year: 365
        case .all: nil
        }
    }

    func interval(earliest: Date?) -> DateInterval {
        let end = DayKey.date(daysFromToday: 1)
        if let days { return DateInterval(start: DayKey.date(daysFromToday: 1 - days), end: end) }
        let start = min(earliest ?? end, end)
        return DateInterval(start: Calendar.current.startOfDay(for: start), end: end)
    }
}
