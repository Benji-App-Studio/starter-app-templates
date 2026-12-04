import Foundation

nonisolated enum MealSlot: String, CaseIterable, Identifiable, Sendable {
    case breakfast, lunch, dinner, snacks

    var id: String { rawValue }

    var title: String {
        switch self {
        case .breakfast: "Breakfast"
        case .lunch: "Lunch"
        case .dinner: "Dinner"
        case .snacks: "Snacks"
        }
    }

    var symbol: String {
        switch self {
        case .breakfast: "sunrise"
        case .lunch: "sun.max"
        case .dinner: "moon.stars"
        case .snacks: "carrot"
        }
    }

    /// The share of the day's energy target each slot suggests.
    var share: Double {
        switch self {
        case .breakfast: 0.25
        case .lunch: 0.35
        case .dinner: 0.3
        case .snacks: 0.1
        }
    }
}
