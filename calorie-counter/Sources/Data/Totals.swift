import Foundation

/// Calories and grams summed over some logs.
struct Totals: Equatable {
    var calories = 0
    var protein = 0.0
    var carbs = 0.0
    var fat = 0.0
    var entries = 0

    static let zero = Totals()

    init(calories: Int = 0, protein: Double = 0, carbs: Double = 0, fat: Double = 0, entries: Int = 0) {
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.entries = entries
    }

    init(_ logs: some Sequence<FoodLog>) {
        for log in logs {
            calories += log.calories
            protein += log.protein
            carbs += log.carbs
            fat += log.fat
            entries += 1
        }
    }

    var macros: Macros { Macros(protein: protein, carbs: carbs, fat: fat) }
}
