import SwiftUI

/// A question: single answers move on when tapped, multi answers wait for Continue.
struct QuestionStep: View {
    let step: OnboardingStep
    let question: OnboardingQuestion
    let selected: Set<String>
    let onSelect: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            StepHeader(step: step)
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(question.options) { option in
                    AnswerCard(option: option, isSelected: selected.contains(option.id), showsCheck: question.allowsMany) {
                        onSelect(option.id)
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selected)
    }
}
