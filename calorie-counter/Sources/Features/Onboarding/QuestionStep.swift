import SwiftUI

/// A question as a label section: heading and heavy rule, the answers as ruled lines with their kcal
/// figure, and the running daily target at the foot.
struct QuestionStep: View {
    let step: OnboardingStep
    let question: OnboardingQuestion

    @Environment(AppModel.self) private var model

    var body: some View {
        let selected = model.answer(question.id)
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            StepHeading(title: step.title, message: step.body)
            VStack(spacing: 0) {
                ForEach(question.options) { option in
                    OptionLine(
                        option: option,
                        figure: TargetMath.figure(questionID: question.id, optionID: option.id),
                        isSelected: selected == option.id
                    ) {
                        model.answers[question.id] = option.id
                    }
                }
            }
            TargetLine(target: model.suggestedTarget)
        }
        .sensoryFeedback(.selection, trigger: selected)
    }
}
