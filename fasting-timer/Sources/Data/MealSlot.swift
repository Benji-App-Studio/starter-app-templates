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

    /// The meal of this hour.
    static func now(_ date: Date, calendar: Calendar = .current) -> MealSlot {
        switch calendar.component(.hour, from: date) {
        case 4..<11: .breakfast
        case 11..<15: .lunch
        case 17..<23: .dinner
        default: .snacks
        }
    }
}
