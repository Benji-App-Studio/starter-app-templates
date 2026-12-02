import SwiftUI

/// The part of onboarding that changes, in its own scroll view under the fixed counter preview.
struct OnboardingStepContent: View {
    let step: OnboardingStep
    let isReady: Bool

    var body: some View {
        ScrollView {
            OnboardingStepBody(step: step, isReady: isReady)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xl)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
