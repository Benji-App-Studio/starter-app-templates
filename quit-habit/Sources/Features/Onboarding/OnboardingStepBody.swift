import SwiftUI

/// The question for this step, or the plan once it is built, without a scroll view of its own.
struct OnboardingStepBody: View {
    @Environment(AppModel.self) private var model
    let step: OnboardingStep
    let isReady: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(step.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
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
    }
}
