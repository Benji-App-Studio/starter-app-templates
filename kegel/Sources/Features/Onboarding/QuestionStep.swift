import SwiftUI

/// A question answered from a list. Single choice moves on by itself; multiple choice has Continue.
struct QuestionStep: View {
    let question: OnboardingQuestion
    let selection: Set<String>
    let onPick: (OnboardingOption) -> Void
    let onContinue: () -> Void

    var body: some View {
        StepScaffold(buttonTitle: question.allowsMultiple ? "Continue" : nil,
                     isEnabled: !selection.isEmpty, onButton: onContinue) {
            StepHeader(title: question.title, subtitle: question.subtitle)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(question.options) { option in
                    ChoiceRow(option: option, isSelected: selection.contains(option.id),
                              showsCheck: true, isRadio: !question.allowsMultiple) { onPick(option) }
                }
            }
            if let note = question.note {
                InfoNote(text: note)
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
