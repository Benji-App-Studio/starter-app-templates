import SwiftUI

/// The part of onboarding that changes: a title, a line of context, and the options. The plan step
/// shows the real numbers being set, then the plan.
struct OnboardingStepView: View {
    @Environment(AppModel.self) private var model
    let step: OnboardingStep
    let plan: FocusSettings
    let isBuilding: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                if step.isPlan {
                    PlanSummary(plan: plan, isBuilding: isBuilding, title: step.title, note: step.body)
                } else {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(step.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                        Text(step.body)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                    }
                }

                if let question = step.question {
                    VStack(spacing: Theme.Spacing.xs) {
                        ForEach(question.options) { option in
                            OnboardingOptionRow(
                                option: option,
                                questionID: question.id,
                                isSelected: model.answer(question.id) == option.id
                            ) {
                                model.answers[question.id] = option.id
                            }
                        }
                    }
                    .sensoryFeedback(.selection, trigger: model.answer(question.id))
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
