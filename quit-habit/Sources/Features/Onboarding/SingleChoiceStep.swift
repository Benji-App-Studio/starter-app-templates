import SwiftUI

/// A question with one answer from a list. Continue unlocks once something is picked.
struct SingleChoiceStep<Option: Identifiable & Hashable>: View {
    let question: String
    let options: [Option]
    let title: (Option) -> String
    @Binding var selection: Option?
    let onContinue: () -> Void

    var body: some View {
        QuizPage(question: question, canContinue: selection != nil, onContinue: onContinue) {
            GustStack(spacing: Theme.Spacing.sm) {
                ForEach(options) { option in
                    AnswerRow(title: title(option), isSelected: selection == option) {
                        selection = option
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
