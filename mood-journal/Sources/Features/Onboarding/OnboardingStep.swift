import Foundation

/// Onboarding's pages, in order. There are no account screens, only a local profile (no sign-in,
/// nothing leaves the device). The last two talk about the free trial and show only when there is one.
enum OnboardingStep: Int, CaseIterable {
    case welcome, profile, mood, age, tests, value, notify, guide, reminder

    static func pages(hasTrial: Bool) -> [OnboardingStep] {
        hasTrial ? allCases : allCases.filter { $0 != .guide && $0 != .reminder }
    }
}
