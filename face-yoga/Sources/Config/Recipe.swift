import Foundation

struct Recipe: Identifiable, Hashable, Sendable {
    struct Ingredient: Hashable, Sendable {
        let name: String
        let amount: String
    }

    let id: String
    let title: String
    let art: String
    let kilocalories: Int
    let tags: [String]
    /// Share of energy from each, in percent.
    let carbs: Int
    let protein: Int
    let fat: Int
    let ingredients: [Ingredient]
    let instructions: String
    var isPro = false
}
