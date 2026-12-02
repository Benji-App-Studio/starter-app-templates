import SwiftUI

/// The question area: a light title, one line under it, then the step's own content.
struct OnboardingStepView: View {
    let step: OnboardingStep
    let plan: NightPlan
    @Binding var selection: String?
    let onBuilt: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(step.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(step.body)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                switch step.kind {
                case .welcome:
                    WelcomePointsView()
                case .question(let question):
                    PlanPreviewLine(plan: plan)
                    VStack(spacing: Theme.Spacing.sm) {
                        ForEach(question.options) { option in
                            OptionRow(option: option, isSelected: selection == option.id) {
                                selection = option.id
                            }
                        }
                    }
                case .plan:
                    PlanStepView(plan: plan, onBuilt: onBuilt)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.hero)
            .padding(.bottom, Theme.Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }
}
