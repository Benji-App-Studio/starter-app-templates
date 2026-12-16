import SwiftUI

extension EnvironmentValues {
    /// The onboarding's progress dot for the current page, read by `OnboardingPage` to draw the dots
    /// above its button. Nil on pages that show no dots.
    @Entry var onboardingDot: Int?
}
