import Foundation

/// What the health question and the age mean for the plan. The app counts; it does not treat. So these
/// answers only make it more careful.
struct Care: Equatable {
    let isYoung: Bool
    let isPregnant: Bool
    let hadEatingDisorder: Bool
    let hasDiabetes: Bool
    let hasHighBloodPressure: Bool

    /// No deficit, no target weight and no date: the goal is to keep the weight.
    var keepsWeight: Bool { isYoung || isPregnant || hadEatingDisorder }
    var allowsFasting: Bool { !keepsWeight && !hasDiabetes }

    /// One plain sentence for the plan page, or nil when there is nothing to say.
    var note: String? {
        if hadEatingDisorder {
            return "You told us about an eating disorder. Counting can make it harder. Please talk to your doctor before you use this app. Your plan has no weight goal."
        }
        if isPregnant {
            return "Your plan keeps your weight steady and has no weight goal. Ask your midwife or doctor how much you need."
        }
        if isYoung {
            return "You are still growing, so your plan has no weight goal. Ask a parent or a doctor before you change how you eat."
        }
        if hasDiabetes {
            return "With diabetes, talk to your doctor before you change how much you eat. Fasting is off in your plan."
        }
        if hasHighBloodPressure {
            return "With high blood pressure, salt matters. Your day page shows it first."
        }
        return nil
    }
}
