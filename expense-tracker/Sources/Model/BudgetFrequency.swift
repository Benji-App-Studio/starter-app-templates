import Foundation

/// How long one budget period lasts. Home, Activity and Insights page through periods of this length.
nonisolated enum BudgetFrequency: String, CaseIterable, Identifiable, Codable, Sendable {
    case day, week, fortnight, month, year

    var id: String { rawValue }

    var title: String {
        switch self {
        case .day: "Day"
        case .week: "Week"
        case .fortnight: "Two weeks"
        case .month: "Month"
        case .year: "Year"
        }
    }

    /// "this month", for a sentence about the open period.
    var thisOne: String {
        switch self {
        case .day: "today"
        case .week: "this week"
        case .fortnight: "these two weeks"
        case .month: "this month"
        case .year: "this year"
        }
    }

    /// "a month", for an amount that comes back.
    var each: String {
        switch self {
        case .day: "a day"
        case .week: "a week"
        case .fortnight: "every two weeks"
        case .month: "a month"
        case .year: "a year"
        }
    }

    /// "Last month", for the bars and the page of a new period.
    var lastOne: String {
        switch self {
        case .day: "yesterday"
        case .week: "last week"
        case .fortnight: "the last two weeks"
        case .month: "last month"
        case .year: "last year"
        }
    }
}
