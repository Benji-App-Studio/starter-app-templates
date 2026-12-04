import Foundation

/// Onboarding's pages, in order. Mirrors the reference flow with the account screens folded into a
/// local profile (no sign-in, nothing leaves the device).
enum OnboardingStep: Int, CaseIterable {
    case welcome, profile, age, tests, value, notify, guide, reminder

    /// The progress dot this page lights; the swipe cards light the first four themselves.
    var dot: Int? {
        switch self {
        case .welcome, .profile, .age, .tests: nil
        case .value: OnboardingConfig.swipeTests.count
        case .notify: OnboardingConfig.swipeTests.count + 1
        case .guide: OnboardingConfig.swipeTests.count + 2
        case .reminder: OnboardingConfig.swipeTests.count + 3
        }
    }
}
