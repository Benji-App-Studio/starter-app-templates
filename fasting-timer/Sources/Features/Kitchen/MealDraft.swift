import Foundation

/// What the form holds before it is saved.
struct MealDraft: Equatable {
    var name = ""
    var slot = MealSlot.lunch
    var date = Date.now
    var kilocalories = ""
    var carbs = ""
    var protein = ""
    var fat = ""
    var isFavorite = false

    init() {}

    init(_ meal: MealEntry) {
        fill(from: meal)
        slot = meal.mealSlot
        date = meal.date
        isFavorite = meal.isFavorite
    }

    var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    mutating func fill(from meal: MealEntry) {
        name = meal.name
        kilocalories = meal.kilocalories > 0 ? "\(meal.kilocalories)" : ""
        carbs = Self.text(meal.carbs)
        protein = Self.text(meal.protein)
        fat = Self.text(meal.fat)
    }

    func write(into meal: MealEntry) {
        meal.name = name.trimmingCharacters(in: .whitespaces)
        meal.slot = slot.rawValue
        meal.date = date
        meal.kilocalories = min(20_000, Int(kilocalories.filter(\.isNumber)) ?? 0)
        meal.carbs = Self.grams(carbs)
        meal.protein = Self.grams(protein)
        meal.fat = Self.grams(fat)
        meal.isFavorite = isFavorite
    }

    private static func text(_ grams: Double) -> String { grams > 0 ? grams.formatted(.number.precision(.fractionLength(0...1)).grouping(.never)) : "" }

    /// Reads "12.5" and "12,5".
    static func grams(_ text: String) -> Double { min(5000, max(0, Double(text.replacing(",", with: ".")) ?? 0)) }
}
