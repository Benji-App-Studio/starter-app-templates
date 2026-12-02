import SwiftUI

/// The part of onboarding that changes: the question for this step, or the plan once it is built.
struct OnboardingStepContent: View {
    @Environment(AppModel.self) private var model
    let step: OnboardingStep
    let isReady: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(step.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text(step.body)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                if let question = step.question {
                    VStack(spacing: Theme.Spacing.xs) {
                        ForEach(question.options) { option in
                            OptionRow(
                                label: option.label,
                                hint: option.hint,
                                symbol: option.symbol,
                                isSelected: model.answer(question.id) == option.id
                            ) {
                                model.answers[question.id] = option.id
                            }
                        }
                    }
                }
                if step.id == OnboardingConfig.planStepID && isReady {
                    PlanDetails(profile: model.profile)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
