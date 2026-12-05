import Foundation

enum Meal: String, Choice {
    case breakfast, lunch, dinner, snack
    var title: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .breakfast: "sunrise"
        case .lunch: "sun.max"
        case .dinner: "moon.stars"
        case .snack: "carrot"
        }
    }
}
