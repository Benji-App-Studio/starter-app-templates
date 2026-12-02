import Foundation

/// How the onboarding answers become a daily calorie target. Reads the question ids `goal` and
/// `activity` and their option ids from `OnboardingConfig`; change both together.
enum TargetMath {
    static let minimum = 1200
    static let maximum = 5000
    static let step = 50

    /// Typical maintenance for an adult by activity level, before the goal adjustment.
    private static let maintenanceByActivity: [String: Int] = [
        "sitting": 1800,
        "light": 2000,
        "active": 2300,
        "very": 2600,
    ]

    private static let adjustmentByGoal: [String: Int] = [
        "lose": -500,
        "maintain": 0,
        "gain": 300,
    ]

    private static let fallbackMaintenance = 2000

    /// Rounded to the 50 kcal step and kept between 1,200 and 5,000.
    static func clamp(_ value: Int) -> Int {
        let stepped = Int((Double(value) / Double(step)).rounded()) * step
        return min(maximum, max(minimum, stepped))
    }

    /// Calories burned on a typical day for the activity answer.
    static func maintenance(answers: [String: String]) -> Int {
        answers["activity"].flatMap { maintenanceByActivity[$0] } ?? fallbackMaintenance
    }

    /// The goal adjustment: −500, 0 or +300.
    static func adjustment(answers: [String: String]) -> Int {
        answers["goal"].flatMap { adjustmentByGoal[$0] } ?? 0
    }

    /// The daily calorie target the onboarding answers suggest.
    static func suggestedTarget(answers: [String: String]) -> Int {
        clamp(maintenance(answers: answers) + adjustment(answers: answers))
    }

    /// Grams per day from a 30 / 40 / 30 split of protein, carbs and fat (4, 4 and 9 kcal per gram).
    static func macroTargets(calories: Int) -> Macros {
        let kcal = Double(calories)
        return Macros(
            protein: (kcal * 0.3 / 4).rounded(),
            carbs: (kcal * 0.4 / 4).rounded(),
            fat: (kcal * 0.3 / 9).rounded()
        )
    }

    /// The share of calories each macro gets, for the plan label.
    static let split = (protein: 30, carbs: 40, fat: 30)

    /// The kcal figure printed beside an onboarding option: maintenance for activity, the
    /// adjustment for the goal.
    static func figure(questionID: String, optionID: String) -> String? {
        switch questionID {
        case "activity": maintenanceByActivity[optionID].map { $0.formatted() }
        case "goal": adjustmentByGoal[optionID].map(signed)
        default: nil
        }
    }

    /// "+300", "−500" (a true minus sign), or "0".
    static func signed(_ value: Int) -> String {
        if value == 0 { return "0" }
        return (value > 0 ? "+" : "\u{2212}") + abs(value).formatted()
    }
}
