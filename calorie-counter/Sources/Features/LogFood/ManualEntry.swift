import Foundation

/// The by-hand form. Fields are text so the form can react on every keystroke (number pads have no
/// Return key to commit a formatted value); they are parsed and checked here. Values are range-checked
/// before they become numbers, so a pasted run of digits can never overflow.
struct ManualEntry: Equatable {
    var name = ""
    var calories = ""
    var protein = ""
    var carbs = ""
    var fat = ""

    /// The most one food can be: anything above is almost certainly a typo.
    static let maxCalories = 9_999.0
    static let maxGrams = 999.0

    /// The fields in the order Next moves through them.
    static let order: [LogField] = [.name, .calories, .protein, .carbs, .fat]

    /// Calories as a whole number, nil when empty or not usable.
    var parsedCalories: Int? {
        guard caloriesProblem(requireValue: true) == nil, let value = Self.number(calories) else { return nil }
        return Int(value.rounded())
    }

    /// Grams: an empty field is zero; nil means the text cannot be used.
    static func grams(_ text: String) -> Double? {
        if isBlank(text) { return 0 }
        guard gramsProblem(text) == nil else { return nil }
        return number(text)
    }

    /// Why the calories cannot be used, or nil. An empty field only counts once the person tried to add.
    func caloriesProblem(requireValue: Bool) -> String? {
        if Self.isBlank(calories) {
            return requireValue ? "Needed to add this food. The packet or menu usually lists it." : nil
        }
        guard let value = Self.number(calories) else { return "Use digits only, like 250." }
        if value <= 0 { return "Enter a number above 0." }
        if value > Self.maxCalories { return "That is more than 9,999 kcal. Check the number, or log it in parts." }
        return nil
    }

    /// Why a grams field cannot be used, or nil. Empty is fine.
    static func gramsProblem(_ text: String) -> String? {
        if isBlank(text) { return nil }
        guard let value = number(text), value >= 0 else { return "Use a number, like 4.5." }
        if value > maxGrams { return "Up to 999 g." }
        return nil
    }

    func problem(for field: LogField, requireValue: Bool) -> String? {
        switch field {
        case .calories: caloriesProblem(requireValue: requireValue)
        case .protein: Self.gramsProblem(protein)
        case .carbs: Self.gramsProblem(carbs)
        case .fat: Self.gramsProblem(fat)
        case .search, .name: nil
        }
    }

    /// The first field that stops the food being added, for focus after a failed Add.
    var firstProblemField: LogField? {
        Self.order.first { problem(for: $0, requireValue: true) != nil }
    }

    /// True once a number has been typed, so closing the sheet asks before throwing it away. The
    /// name alone does not count: it is often carried over from the search.
    var hasNumbers: Bool {
        [calories, protein, carbs, fat].contains { !Self.isBlank($0) }
    }

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Quick add" : trimmed
    }

    init() {}

    init(estimate: FoodEstimate) {
        name = estimate.name
        calories = String(Int(min(max(Double(estimate.calories), 0), Self.maxCalories)))
        protein = Self.text(grams: estimate.protein)
        carbs = Self.text(grams: estimate.carbs)
        fat = Self.text(grams: estimate.fat)
    }

    private static func text(grams: Double) -> String {
        String(Int(min(max(grams, 0), maxGrams).rounded()))
    }

    private static func isBlank(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// A finite number from the text, accepting a comma as the decimal mark.
    private static func number(_ text: String) -> Double? {
        guard let value = Double(text.trimmingCharacters(in: .whitespaces).replacing(",", with: ".")),
              value.isFinite else { return nil }
        return value
    }
}
