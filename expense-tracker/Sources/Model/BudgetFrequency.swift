import Foundation

/// How long one budget period lasts. Home, Transactions and Insights page through periods of this length.
nonisolated enum BudgetFrequency: String, CaseIterable, Identifiable, Codable, Sendable {
    case day, week, fortnight, month, year

    var id: String { rawValue }

    var title: String {
        switch self {
        case .day: "Day"
        case .week: "Week"
        case .fortnight: "Fortnightly"
        case .month: "Month"
        case .year: "Year"
        }
    }
}
