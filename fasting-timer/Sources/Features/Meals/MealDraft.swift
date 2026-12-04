import Foundation

/// What the add-meal form holds before it is saved.
struct MealDraft: Equatable {
    var name = ""
    var kilocalories = ""
    var carbs = ""
    var protein = ""
    var fat = ""

    var kcal: Int? { Int(kilocalories.filter(\.isNumber)) }
    var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && kcal != nil }

    static func grams(_ text: String) -> Double {
        Double(text.replacing(",", with: ".")) ?? 0
    }
}
