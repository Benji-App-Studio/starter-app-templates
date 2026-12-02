import Foundation

/// What a `FoodScanner` returns: the by-hand form is filled with it for the person to check.
struct FoodEstimate {
    let name: String
    let calories: Int
    let protein: Double
    let carbs: Double
    let fat: Double
}
