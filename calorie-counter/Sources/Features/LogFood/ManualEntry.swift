import Foundation

/// The by-hand form. Fields are text so the Add button can react on every keystroke (number pads
/// have no Return key to commit a formatted value); they are parsed here.
struct ManualEntry: Equatable {
    var name = ""
    var calories = ""
    var protein = ""
    var carbs = ""
    var fat = ""

    /// Calories as a whole number, nil when empty, not a number, or not above zero.
    var parsedCalories: Int? {
        guard let value = Self.number(calories), value > 0 else { return nil }
        return Int(value.rounded())
    }

    /// Grams: an empty field is zero; nil means the text is not a number of zero or more.
    static func grams(_ text: String) -> Double? {
        if text.trimmingCharacters(in: .whitespaces).isEmpty { return 0 }
        guard let value = number(text), value >= 0 else { return nil }
        return value
    }

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Quick add" : trimmed
    }

    init() {}

    init(estimate: FoodEstimate) {
        name = estimate.name
        calories = String(estimate.calories)
        protein = String(Int(estimate.protein.rounded()))
        carbs = String(Int(estimate.carbs.rounded()))
        fat = String(Int(estimate.fat.rounded()))
    }

    private static func number(_ text: String) -> Double? {
        Double(text.trimmingCharacters(in: .whitespaces).replacing(",", with: "."))
    }
}
