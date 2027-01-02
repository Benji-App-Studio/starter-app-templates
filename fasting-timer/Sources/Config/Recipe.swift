import Foundation

/// A recipe in the kitchen. Locked unless `isFree` or Pro is active.
struct Recipe: Identifiable, Hashable {
    let id: String
    let title: String
    let image: String
    let minutes: Int
    let kilocalories: Int
    let carbs: Double
    let protein: Double
    let fat: Double
    let slot: MealSlot
    let ingredients: [String]
    let steps: [String]
    let isFree: Bool
}
