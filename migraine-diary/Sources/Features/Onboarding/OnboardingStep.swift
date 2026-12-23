import Foundation

/// The five onboarding screens, in order. No account step: everything stays on the phone.
enum OnboardingStep: Int, CaseIterable, Comparable {
    case welcome, notifications, region, goals, privacy

    static func < (lhs: OnboardingStep, rhs: OnboardingStep) -> Bool { lhs.rawValue < rhs.rawValue }

    var next: OnboardingStep? { OnboardingStep(rawValue: rawValue + 1) }
    var previous: OnboardingStep? { OnboardingStep(rawValue: rawValue - 1) }
}
