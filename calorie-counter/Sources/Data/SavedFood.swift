import Foundation
import SwiftData

/// A food the person typed in and wants to keep: "My foods" when adding.
@Model
final class SavedFood {
    var name: String
    var serving: String
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
    var createdAt: Date

    init(name: String, serving: String, calories: Int, protein: Double, carbs: Double, fat: Double, createdAt: Date = .now) {
        self.name = name
        self.serving = serving
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.createdAt = createdAt
    }

    var food: Food {
        Food(id: "mine-\(createdAt.timeIntervalSince1970)", name: name, serving: serving, calories: calories,
             protein: protein, carbs: carbs, fat: fat)
    }
}
