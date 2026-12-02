import Foundation

/// Nutrition per serving from the built-in list. Grams are rounded; calories are typical values.
struct Food: Identifiable, Hashable {
    let id: String
    let name: String
    let serving: String
    let calories: Int
    let protein: Double
    let carbs: Double
    let fat: Double
}
