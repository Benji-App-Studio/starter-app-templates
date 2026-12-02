import SwiftUI

/// The part of onboarding that changes: the title, one line, and the answers (or the plan).
struct OnboardingStepContent: View {
    @Environment(AppModel.self) private var model
    let step: OnboardingStep
    let onBuilt: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(step.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(step.body)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let question = step.question {
                    OptionList(question: question)
                } else if step.id == "plan" {
                    PlanBuildView(answers: model.answers, onBuilt: onBuilt)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicatorsFlash(onAppear: true)
    }
}
