import Foundation

/// The steps before the plans, in the order you see them. The raw value is saved, so you go on where
/// you stopped. Never reuse a number: 1, 8, 11, 12 and 14 belonged to steps that are gone.
enum OnboardingStep: Int {
    case welcome = 0, goal = 2, startFocus = 3, familiarity = 4, flexibility = 5, routine = 6, exercise = 7,
         preferences = 9, sleep = 10, firstStretch = 15, plan = 13

    static let order: [OnboardingStep] = [.welcome, .goal, .startFocus, .familiarity, .flexibility, .routine, .exercise,
                                          .preferences, .sleep, .firstStretch, .plan]
    static let questions: [OnboardingStep] = order.filter { $0.question != nil }

    /// A number from an older version goes to the step that comes next now.
    init(saved: Int) {
        self = switch saved {
        case 1: .goal
        case 8: .preferences
        case 11, 12: .firstStretch
        case 14: .plan
        default: OnboardingStep(rawValue: saved) ?? .welcome
        }
    }

    private var place: Int { Self.order.firstIndex(of: self) ?? 0 }
    var next: OnboardingStep? { place + 1 < Self.order.count ? Self.order[place + 1] : nil }
    var previous: OnboardingStep? { place > 0 ? Self.order[place - 1] : nil }

    /// How many questions come before this step.
    var questionsBefore: Int { Self.order[..<place].count { $0.question != nil } }

    var question: String? {
        switch self {
        case .welcome, .firstStretch, .plan: nil
        case .goal: "What do you want most?"
        case .startFocus: "Where should we start?"
        case .familiarity: "Have you stretched before?"
        case .flexibility: "How flexible do you feel?"
        case .routine: "What is a normal day like?"
        case .exercise: "How often do you exercise?"
        case .preferences: "What else do you like to do?"
        case .sleep: "How long do you sleep?"
        }
    }

    /// You can choose more than one answer.
    var takesMany: Bool { self == .preferences }
}
