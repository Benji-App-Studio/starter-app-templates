import SwiftUI

/// The question area: a visual or the answer tiles, with the title and line above them.
struct OnboardingStepView: View {
    let step: OnboardingStep
    let starters: [Starter]
    @Binding var kept: Set<Int>
    let built: Int

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                if step.kind == .welcome {
                    WelcomeBoard()
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(step.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(step.body)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }

                if let question = step.question {
                    ChoiceGrid(question: question)
                }

                if step.kind == .plan {
                    PlanBoard(starters: starters, kept: $kept, built: built)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(.center)
    }
}
