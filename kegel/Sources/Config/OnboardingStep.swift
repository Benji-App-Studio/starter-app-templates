import Foundation

/// The fifteen onboarding steps, in the reference app's order. Questions the reference asks on
/// separate pages that we leave out are listed in the README.
enum OnboardingStep: Int, CaseIterable, Sendable {
    case goal, age, body, proof, heard, erection, reminder, finish, sleep, habits, stress, bladder,
         learn, building, ready

    var number: Int { rawValue + 1 }
    static let count = allCases.count

    var next: OnboardingStep? { OnboardingStep(rawValue: rawValue + 1) }
    var previous: OnboardingStep? { OnboardingStep(rawValue: rawValue - 1) }

    /// The question this step asks, if it is a question.
    var question: OnboardingQuestion? {
        switch self {
        case .goal: OnboardingConfig.goal
        case .age: OnboardingConfig.age
        case .body: OnboardingConfig.body
        case .heard: OnboardingConfig.heard
        case .erection: OnboardingConfig.erection
        case .finish: OnboardingConfig.finish
        case .sleep: OnboardingConfig.sleep
        case .habits: OnboardingConfig.habits
        case .stress: OnboardingConfig.stress
        case .bladder: OnboardingConfig.bladder
        case .proof, .reminder, .learn, .building, .ready: nil
        }
    }

    /// The loader and the result hide the back button: the plan is being made.
    var showsBack: Bool {
        self != .goal && self != .building && self != .ready
    }
}
