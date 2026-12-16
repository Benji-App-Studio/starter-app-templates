import Foundation

/// The two windows the Summary sheet can count: since midnight, or the last 24 hours.
enum SummaryRange: Hashable {
    case today, last24Hours

    var title: String { self == .today ? "Today" : "Last 24 Hours" }

    func contains(_ date: Date, now: Date = .now) -> Bool {
        switch self {
        case .today: Calendar.current.isDateInToday(date)
        case .last24Hours: date > now.addingTimeInterval(-86_400) && date <= now
        }
    }
}
