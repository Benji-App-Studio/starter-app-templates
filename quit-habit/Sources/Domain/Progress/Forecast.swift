import Foundation

/// "Forecasts" rows on a metric page: what a day, week, month and year add.
nonisolated enum Forecast: String, CaseIterable, Identifiable, Sendable {
    case day, week, month, year

    var id: String { rawValue }

    var title: String {
        switch self {
        case .day: "Per day"
        case .week: "Per week"
        case .month: "Per month"
        case .year: "Per year"
        }
    }

    var days: Double {
        switch self {
        case .day: 1
        case .week: 7
        case .month: 30
        case .year: 365
        }
    }
}
