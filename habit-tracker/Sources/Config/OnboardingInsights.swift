import Foundation

/// What the app does with the onboarding answers: the goals shown on Me, the category New Habit
/// opens on, and the line explaining why.
enum OnboardingInsights {
    /// The `drive` answers, in the order they were offered.
    static func goals(_ answers: [String: String]) -> [String] {
        list(answers["drive"])
    }

    /// The `struggles` answers.
    static func struggles(_ answers: [String: String]) -> [String] {
        list(answers["struggles"])
    }

    /// The presets New Habit opens on, from the first goal.
    static func category(_ answers: [String: String]) -> HabitCategory {
        switch goals(answers).first {
        case "Improve my health": .health
        case "Reach my goals": .time
        case "Become who I want to be": .life
        default: .popular
        }
    }

    /// A short line for the Me goals card, from how often the person procrastinates.
    static func tip(_ answers: [String: String]) -> String {
        switch answers["procrastinate"] {
        case "Often", "Sometimes": "Start with one small habit and a reminder. Tiny wins beat big plans."
        case "Rarely", "Never": "You act fast. Add a habit for each goal and keep the streaks going."
        default: "Pick one habit per goal and log it every day."
        }
    }

    private static func list(_ value: String?) -> [String] {
        (value ?? "").split(separator: "|").map(String.init)
    }
}
