import SwiftUI

/// Nine icons in a roomy grid under the question, resting low on the page.
struct IconStep: View {
    let step: OnboardingStep

    var body: some View {
        HeadingAndBody(title: step.title, subtitle: step.subtitle) {
            AppIconGrid()
                .padding(.horizontal, Theme.Spacing.xs)
        }
    }
}
