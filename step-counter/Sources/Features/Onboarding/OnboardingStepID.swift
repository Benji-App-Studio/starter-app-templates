/// The onboarding pages, in order.
enum OnboardingStepID: Int, CaseIterable {
    case welcome, profile, motion, body, goal, stepGoal, reminders, health, done

    /// Pages that count towards the progress dashes (the welcome page has none).
    static let counted = allCases.count - 1

    var next: OnboardingStepID? { OnboardingStepID(rawValue: rawValue + 1) }
    var previous: OnboardingStepID? { OnboardingStepID(rawValue: rawValue - 1) }

    var primaryTitle: String {
        switch self {
        case .welcome: "Get started"
        case .motion: "Turn on motion access"
        case .reminders: "Turn on reminders"
        case .health: "Connect Apple Health"
        case .done: "Let's go"
        case .profile, .body, .goal, .stepGoal: "Continue"
        }
    }

    /// The quiet second action on permission pages.
    var secondaryTitle: String? {
        switch self {
        case .motion, .reminders: "Not now"
        case .health: "Skip"
        default: nil
        }
    }
}
