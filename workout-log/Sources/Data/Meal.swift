import Foundation
import SwiftData

/// One logged food entry on the Nutrition tab. Typed in by hand; there is no food database.
@Model
final class Meal {
    var date: Date
    /// `MealSlot` raw value.
    var slot: String
    var name: String
    var kcal: Int
    var proteinG: Double
    var carbsG: Double
    var fatG: Double

    init(date: Date = .now, slot: MealSlot, name: String, kcal: Int, proteinG: Double, carbsG: Double, fatG: Double) {
        self.date = date
        self.slot = slot.rawValue
        self.name = name
        self.kcal = kcal
        self.proteinG = proteinG
        self.carbsG = carbsG
        self.fatG = fatG
    }

    var mealSlot: MealSlot { MealSlot(rawValue: slot) ?? .snack }
}
