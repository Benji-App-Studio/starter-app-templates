import Foundation

/// The values of a food that was just deleted, copied before the delete so Undo can put it back
/// without touching the deleted model. It comes back with its original time, so it returns to the
/// same place in its meal.
struct DeletedFood: Identifiable, Equatable {
    let id = UUID()
    let day: Int
    let meal: Meal
    let name: String
    let servings: Double
    let calories: Int
    let protein: Double
    let carbs: Double
    let fat: Double
    let createdAt: Date

    init(_ log: FoodLog) {
        day = log.day
        meal = log.meal
        name = log.name
        servings = log.servings
        calories = log.calories
        protein = log.protein
        carbs = log.carbs
        fat = log.fat
        createdAt = log.createdAt
    }

    func makeLog() -> FoodLog {
        FoodLog(
            day: day,
            meal: meal,
            name: name,
            servings: servings,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            createdAt: createdAt
        )
    }
}
