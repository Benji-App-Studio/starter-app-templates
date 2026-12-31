import SwiftUI

/// A two-option question shown as two big cards side by side ("Have you tried other apps?").
struct SquareQuestionStep: View {
    @Environment(AppModel.self) private var model
    let question: OnboardingQuestion

    var body: some View {
        let selected = model.answer(question.id)
        QuestionPage(bubble: question.bubble, title: question.title) {
            HStack(spacing: Theme.Spacing.md) {
                ForEach(Array(question.options.enumerated()), id: \.element.id) { index, option in
                    let isOn = selected == option.id
                    SquareChoiceCard(title: option.label, isSelected: isOn) {
                        model.setAnswer(option.id, for: question.id)
                    } art: {
                        Image(systemName: option.symbol ?? "")
                            .font(Theme.Typeface.numeralMedium)
                            .foregroundStyle(isOn ? Theme.select : Theme.muted)
                    }
                    .racked(1 + index)
                }
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
    }
}
