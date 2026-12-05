import Foundation

/// The statistics ranges.
enum WalkRange: String, CaseIterable, Identifiable {
    case today, week, month, all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: "Today"
        case .week: "Week"
        case .month: "Month"
        case .all: "All"
        }
    }

    func contains(_ date: Date) -> Bool {
        let calendar = Calendar.current
        switch self {
        case .today: return calendar.isDateInToday(date)
        case .week: return calendar.isDate(date, equalTo: .now, toGranularity: .weekOfYear)
        case .month: return calendar.isDate(date, equalTo: .now, toGranularity: .month)
        case .all: return true
        }
    }
}
