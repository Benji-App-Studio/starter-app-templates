import Foundation

enum OnboardingStep: Hashable {
    case welcome, goal, language, level, pace, firstCard, boxes, habits, curve, science, privacy, reminder, packing

    /// The order for one goal. The language questions only appear for "Learn a language".
    static func flow(goal: String?) -> [OnboardingStep] {
        [.welcome, .goal] + (goal == OnboardingConfig.languageGoal ? [.language, .level] : [])
            + [.pace, .firstCard, .boxes, .habits, .curve, .science, .privacy, .reminder, .packing]
    }
}
