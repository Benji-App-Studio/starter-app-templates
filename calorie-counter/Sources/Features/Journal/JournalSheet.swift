import SwiftData

/// The sheets the Journal can open.
enum JournalSheet: Identifiable {
    case addFood(Meal)
    case editLog(FoodLog)
    case activity
    case fasting
    case diary
    case offer

    var id: String {
        switch self {
        case let .addFood(meal): "food-\(meal.rawValue)"
        case let .editLog(log): "log-\(log.persistentModelID.hashValue)"
        case .activity: "activity"
        case .fasting: "fasting"
        case .diary: "diary"
        case .offer: "offer"
        }
    }
}
