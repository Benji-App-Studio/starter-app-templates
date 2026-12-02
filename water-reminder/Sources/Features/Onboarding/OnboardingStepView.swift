import SwiftUI

/// The changing part of onboarding: the step's title and body, then its options, the welcome
/// lines, or the plan.
struct OnboardingStepView: View {
    let step: OnboardingStep
    let isBuilding: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(step.isPlan && isBuilding ? OnboardingConfig.buildingTitle : step.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.opacity)
                        .accessibilityAddTraits(.isHeader)
                    Text(step.isPlan && isBuilding ? OnboardingConfig.buildingBody : step.body)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.opacity)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let question = step.question {
                    OptionList(question: question)
                } else if step.isPlan {
                    PlanSummary(isBuilding: isBuilding)
                } else {
                    WelcomeLines()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }
}
