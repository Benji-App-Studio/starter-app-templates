import Foundation

/// The quiz answers, stored as text by question id so they persist in UserDefaults. Multi-select answers
/// join their option ids with "|". The typed accessors below are what the rest of the app reads.
struct QuizAnswers: Equatable {
    var values: [String: String]

    init(_ values: [String: String] = [:]) {
        self.values = values
    }

    subscript(id: String) -> String? {
        get { values[id] }
        set { values[id] = newValue }
    }

    func selections(_ id: String) -> Set<String> {
        guard let raw = values[id], !raw.isEmpty else { return [] }
        return Set(raw.split(separator: "|").map(String.init))
    }

    mutating func setSelections(_ id: String, _ ids: Set<String>) {
        values[id] = ids.sorted().joined(separator: "|")
    }

    var name: String { values["name"]?.trimmingCharacters(in: .whitespaces) ?? "" }
    var goal: Goal { values["goal"].flatMap(Goal.init) ?? .healthy }
    var gender: String? { values["gender"] }
    var age: Int? { values["age"].flatMap(Int.init) }
    var heightCm: Double? { values["height"].flatMap(Double.init) }
    var weightKg: Double? { values["weight"].flatMap(Double.init) }
    /// The weight to reach, nil when the plan keeps the weight.
    var targetKg: Double? { asksTarget ? values["target"].flatMap(Double.init) : nil }
    /// 0 slowly, 1 in the middle, 2 faster.
    var pace: Int { min(2, max(0, values["pace"].flatMap(Int.init) ?? 1)) }
    var imperial: Bool { values["units"] == "imperial" }

    var asksTarget: Bool { goal.asksTargetWeight && !care.keepsWeight }

    var care: Care {
        let conditions = selections("conditions")
        return Care(
            isYoung: age.map { $0 < 18 } ?? false,
            isPregnant: conditions.contains("pregnancy"),
            hadEatingDisorder: conditions.contains("eatingdisordersanorexiabulimia"),
            hasDiabetes: conditions.contains("diabetes"),
            hasHighBloodPressure: conditions.contains("hypertensionorhighbloodpressure")
        )
    }

    /// Foods and recipes with one of these come last or not at all.
    var avoids: Set<FoodTag> {
        var tags = Set(selections("avoid").compactMap(FoodTag.init(rawValue:)))
        switch values["eating"] {
        case "vegan": tags.formUnion([.meat, .fish, .dairy, .egg])
        case "vegetarian": tags.formUnion([.meat, .fish])
        case "pescatarian": tags.insert(.meat)
        default: break
        }
        return tags
    }

    var snacks: Bool { values["snacking"] == "yes" }
    /// The meal that is hardest to keep, for the first reminder.
    var hardMeal: Meal? { values["hardMeal"].flatMap(Meal.init(rawValue:)) }

    func weightText(_ kg: Double) -> String { Units.weight(kg, imperial: imperial) }
}
