import Foundation

/// What the log sheet opens with: the day it adds to and the meal picked first.
struct LogRequest: Identifiable {
    let day: Int
    let meal: Meal

    var id: String { "\(day)-\(meal.rawValue)" }
}
