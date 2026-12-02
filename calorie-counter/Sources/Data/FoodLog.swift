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

    var meal: Meal { Meal(rawValue: mealID) ?? .snack }

    init(
        day: Int,
        meal: Meal,
        name: String,
        servings: Double,
        calories: Int,
        protein: Double,
        carbs: Double,
        fat: Double,
        createdAt: Date = .now
    ) {
        self.day = day
        self.mealID = meal.rawValue
        self.name = name
        self.servings = servings
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.createdAt = createdAt
    }
}
