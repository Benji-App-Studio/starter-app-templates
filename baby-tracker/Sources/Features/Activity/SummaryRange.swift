import Foundation

/// The two windows the Summary sheet can count: since midnight, or the last 24 hours.
enum SummaryRange: Hashable {
    case today, last24Hours

    var title: String { self == .today ? "Today" : "Last 24 hours" }

    func span(today: Date, now: Date = .now) -> DateInterval {
        self == .today ? DayStats.span(of: today) : DateInterval(start: now.addingTimeInterval(-86_400), end: now.addingTimeInterval(1))
    }
}
