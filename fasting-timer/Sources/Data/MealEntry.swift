import Foundation
import SwiftData

/// One logged meal. Macros are grams; all numbers are what the person typed or picked.
@Model
final class MealEntry {
    var date: Date
    /// `MealSlot` raw value.
    var slot: String
    var name: String
    var portion: String
    var kilocalories: Int
    var carbs: Double
    var protein: Double
    var fat: Double
    var isFavorite: Bool

    init(date: Date, slot: MealSlot, name: String, portion: String = "", kilocalories: Int,
         carbs: Double = 0, protein: Double = 0, fat: Double = 0, isFavorite: Bool = false) {
        self.date = date
        self.slot = slot.rawValue
        self.name = name
        self.portion = portion
        self.kilocalories = kilocalories
        self.carbs = carbs
        self.protein = protein
        self.fat = fat
        self.isFavorite = isFavorite
    }

    var mealSlot: MealSlot { MealSlot(rawValue: slot) ?? .snacks }
}
