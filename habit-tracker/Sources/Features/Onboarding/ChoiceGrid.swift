import SwiftUI

/// Answers as keys in two columns. The chosen key fills with the accent.
struct ChoiceGrid: View {
    @Environment(AppModel.self) private var model
    let question: OnboardingQuestion

    private let columns = [
        GridItem(.flexible(), spacing: Theme.Spacing.sm),
        GridItem(.flexible(), spacing: Theme.Spacing.sm),
    ]

    var body: some View {
        let answer = model.answer(question.id)
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            ForEach(question.options) { option in
                ChoiceKey(option: option, isSelected: answer == option.id) {
                    model.answers[question.id] = option.id
                }
            }
        }
        .sensoryFeedback(.selection, trigger: answer)
    }
}
