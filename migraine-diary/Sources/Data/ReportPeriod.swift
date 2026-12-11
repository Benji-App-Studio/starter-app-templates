import Foundation

/// The window a report or chart covers.
enum ReportPeriod: String, CaseIterable, Identifiable {
    case days30, days90, all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .days30: "30 days"
        case .days90: "90 days"
        case .all: "All"
        }
    }

    /// The first moment in the window, or nil for everything.
    func start(now: Date = .now) -> Date? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        switch self {
        case .days30: return calendar.date(byAdding: .day, value: -29, to: today)
        case .days90: return calendar.date(byAdding: .day, value: -89, to: today)
        case .all: return nil
        }
    }
}
