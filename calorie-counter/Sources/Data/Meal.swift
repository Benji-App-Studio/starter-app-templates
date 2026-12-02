import Foundation

enum Meal: String, CaseIterable, Identifiable {
    case breakfast, lunch, dinner, snack

    var id: String { rawValue }

    var label: String {
        switch self {
        case .breakfast: "Breakfast"
        case .lunch: "Lunch"
        case .dinner: "Dinner"
        case .snack: "Snacks"
        }
    }

    /// The meal most people are logging at this hour.
    static func forTime(_ date: Date = .now) -> Meal {
        let hour = Calendar.current.component(.hour, from: date)
        if hour < 11 { return .breakfast }
        if hour < 15 { return .lunch }
        if hour < 21 { return .dinner }
        return .snack
    }
}
