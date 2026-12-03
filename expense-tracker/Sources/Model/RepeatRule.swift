import Foundation

/// How often a transaction comes back. Occurrences are written into the ledger as their dates arrive.
nonisolated enum RepeatRule: String, CaseIterable, Identifiable, Codable, Sendable {
    case never, daily, weekly, fortnightly, monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .never: "Never"
        case .daily: "Daily"
        case .weekly: "Weekly"
        case .fortnightly: "Fortnightly"
        case .monthly: "Monthly"
        }
    }

    /// The occurrence after `date`, or nil for `.never`.
    func next(after date: Date, calendar: Calendar = .current) -> Date? {
        switch self {
        case .never: nil
        case .daily: calendar.date(byAdding: .day, value: 1, to: date)
        case .weekly: calendar.date(byAdding: .day, value: 7, to: date)
        case .fortnightly: calendar.date(byAdding: .day, value: 14, to: date)
        case .monthly: calendar.date(byAdding: .month, value: 1, to: date)
        }
    }
}
