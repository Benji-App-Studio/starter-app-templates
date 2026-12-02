import SwiftUI

/// The part of onboarding that changes: the step's title, its line and its answers. Only this view
/// fades between steps; the header, the plan table and the button stay where they are.
struct OnboardingStepView: View {
    let step: OnboardingStep
    let plan: StarterPlan
    let isBuilt: Bool

    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(step.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(step.body)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let question = step.question {
                    ChoiceGrid(question: question, selected: model.answer(question.id)) { id in
                        model.answers[question.id] = id
                    }
                }
                if step.kind == .plan {
                    PlanSummary(plan: plan, isBuilt: isBuilt)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .sensoryFeedback(.selection, trigger: step.question.flatMap { model.answer($0.id) })
    }
}
