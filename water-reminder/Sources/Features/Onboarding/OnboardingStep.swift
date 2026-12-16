import Foundation

/// Onboarding's steps in order. The paywall follows the last one.
enum OnboardingStep: Int, CaseIterable {
    case intro, units, firstSip, reminders, goal, loader

    var next: OnboardingStep? { OnboardingStep(rawValue: rawValue + 1) }
    /// Steps with SKIP in the top corner.
    var skippable: Bool { self == .units || self == .firstSip || self == .reminders }
}
