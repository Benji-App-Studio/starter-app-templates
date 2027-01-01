import Foundation

/// A food and its values for one serving.
nonisolated struct Food: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let serving: String
    let calories: Int
    let protein: Double
    let carbs: Double
    let fat: Double
    /// Nil when they are not known: a food typed by hand or logged before the app kept them.
    var nutrients: Nutrients?
    var tags: Set<FoodTag> = []

    func calories(for servings: Double) -> Int { Int((Double(calories) * servings).rounded()) }
}
