import SwiftUI

struct IconStep: View {
    let step: OnboardingStep

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.section) {
                StepHeading(title: step.title, subtitle: step.subtitle)
                AppIconGrid()
                    .padding(.horizontal, Theme.Spacing.md)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }
}
