import Foundation

enum Meal: String, Choice {
    case breakfast, lunch, dinner, snack
    var title: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .breakfast: "meal-breakfast"
        case .lunch: "meal-lunch"
        case .dinner: "meal-dinner"
        case .snack: "meal-snack"
        }
    }
}
