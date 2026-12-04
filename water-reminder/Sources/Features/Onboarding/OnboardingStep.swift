import Foundation

/// Onboarding's steps in order. The paywall follows the last one.
enum OnboardingStep: Int, CaseIterable {
    case intro, units, firstSip, reminders, goal, loader

    var previous: OnboardingStep? { OnboardingStep(rawValue: rawValue - 1) }
    var next: OnboardingStep? { OnboardingStep(rawValue: rawValue + 1) }
}
