import SwiftUI

/// A question: single answers move on when tapped, multi answers wait for Continue.
struct QuestionStep: View {
    let step: OnboardingStep
    let question: OnboardingQuestion
    let selected: Set<String>
    let onSelect: (String) -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            StepHeader(step: step)
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(question.options) { option in
                    AnswerCard(option: option, isSelected: selected.contains(option.id)) {
                        onSelect(option.id)
                    }
                }
            }
        }
        .padding(.top, Theme.Spacing.lg)
        .sensoryFeedback(.selection, trigger: selected)
    }
}
