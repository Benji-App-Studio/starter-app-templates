import SwiftUI

extension EnvironmentValues {
    /// The onboarding's progress dots for the current page, drawn by `OnboardingPage` above its
    /// button. Nil on pages that show no dots.
    @Entry var onboardingDots: OnboardingDots?
}
