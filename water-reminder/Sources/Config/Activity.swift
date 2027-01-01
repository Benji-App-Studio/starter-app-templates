import Foundation

/// How much the person moves on a usual day.
enum Activity: String, CaseIterable, Identifiable, Sendable {
    case low, medium, high
    var id: String { rawValue }
    var title: String {
        switch self {
        case .low: "I sit most of the day"
        case .medium: "I walk or stand a lot"
        case .high: "Sport or hard work"
        }
    }
    /// For a narrow place.
    var short: String {
        switch self {
        case .low: "Mostly sitting"
        case .medium: "Walking, standing"
        case .high: "Sport, hard work"
        }
    }
    var symbol: String {
        switch self {
        case .low: "figure.seated.side"
        case .medium: "figure.walk"
        case .high: "figure.run"
        }
    }
}
