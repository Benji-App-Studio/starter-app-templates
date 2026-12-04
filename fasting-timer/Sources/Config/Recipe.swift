import Foundation

/// A recipe on the Meals tab. Locked unless `isFree` or the person has PRO.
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
