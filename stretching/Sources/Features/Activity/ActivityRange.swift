import Foundation

/// The Week / Month / Year / All switch on Activity.
enum ActivityRange: String, CaseIterable, Identifiable {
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

    /// Where the range starts, or nil for all time.
    var start: Date? {
        let calendar = Calendar.current
        let now = Date.now
        return switch self {
        case .week: calendar.dateInterval(of: .weekOfYear, for: now)?.start
        case .month: calendar.dateInterval(of: .month, for: now)?.start
        case .year: calendar.dateInterval(of: .year, for: now)?.start
        case .all: nil
        }
    }
}
