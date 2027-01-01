import Foundation
import SwiftData

/// One logged food. Calories and grams are totals for the servings logged.
@Model
final class FoodLog {
    /// Local calendar day as `yyyymmdd` (see `DayKey`), so a late snack stays on the day it was eaten.
    var day: Int
    /// `Meal.rawValue`, stored as text so queries stay simple.
    var mealID: String
    var name: String
    var servings: Double
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
    var createdAt: Date
    /// What one serving is, "1 cup". Empty for foods logged before the app kept it.
    var serving: String = ""
    /// Nil when nobody knows them (a food typed by hand).
    var fiber: Double?
    var sugars: Double?
    var saturatedFat: Double?
    var sodium: Double?

    var meal: Meal { Meal(rawValue: mealID) ?? .snack }

    /// Totals for the servings logged. Older rows of built-in foods get them from the list.
    var nutrients: Nutrients? {
        if let fiber, let sugars, let saturatedFat, let sodium {
            return Nutrients(fiber: fiber, sugars: sugars, saturatedFat: saturatedFat, sodium: sodium)
        }
        return FoodCatalog.food(named: name)?.nutrients.map { $0 * servings }
    }

    init(day: Int, meal: Meal, food: Food, servings: Double, createdAt: Date = .now) {
        self.day = day
        mealID = meal.rawValue
        name = food.name
        self.servings = servings
        calories = food.calories(for: servings)
        protein = food.protein * servings
        carbs = food.carbs * servings
        fat = food.fat * servings
        self.createdAt = createdAt
        serving = food.serving
        let nutrients = food.nutrients.map { $0 * servings }
        fiber = nutrients?.fiber
        sugars = nutrients?.sugars
        saturatedFat = nutrients?.saturatedFat
        sodium = nutrients?.sodium
    }

    /// The food this row was made from, for one serving, so it can be logged again or changed.
    var food: Food {
        let share = 1 / max(servings, 0.01)
        let known = FoodCatalog.food(named: name)
        return Food(
            id: known?.id ?? "log-\(name)", name: name, serving: serving.isEmpty ? known?.serving ?? "1 serving" : serving,
            calories: Int((Double(calories) * share).rounded()), protein: protein * share, carbs: carbs * share, fat: fat * share,
            nutrients: nutrients.map { $0 * share }, tags: known?.tags ?? []
        )
    }

    /// Scales everything from the values now to another number of servings.
    func setServings(_ next: Double) {
        let scale = next / max(servings, 0.01)
        let now = nutrients.map { $0 * scale }
        calories = Int((Double(calories) * scale).rounded())
        protein *= scale
        carbs *= scale
        fat *= scale
        fiber = now?.fiber
        sugars = now?.sugars
        saturatedFat = now?.saturatedFat
        sodium = now?.sodium
        servings = next
    }
}
