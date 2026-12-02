import SwiftUI

/// The question being written in: a serif title, one line of context, and the answers as ruled lines.
struct QuestionBlock: View {
    let step: OnboardingStep
    let question: OnboardingQuestion

    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            StepTitle(title: step.title, detail: step.body)
            VStack(spacing: 0) {
                Rule()
                ForEach(question.options) { option in
                    OptionLine(option: option, isSelected: model.answer(question.id) == option.id) {
                        model.answers[question.id] = option.id
                    }
                    Rule()
                }
            }
        }
        .sensoryFeedback(.selection, trigger: model.answer(question.id))
    }
}
