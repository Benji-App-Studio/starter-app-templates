import SwiftUI

/// "I am…": the two bodies the app draws its muscle maps on. The chosen one fills with colour.
struct SexStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let question = OnboardingConfig.sex
        let selected = model.answer(question.id)
        QuestionPage(bubble: question.bubble, title: question.title) {
            HStack(spacing: Theme.Spacing.md) {
                ForEach(Array(question.options.enumerated()), id: \.element.id) { index, option in
                    let isOn = selected == option.id
                    SquareChoiceCard(title: option.label, isSelected: isOn) {
                        model.setAnswer(option.id, for: question.id)
                    } art: {
                        BodyFigureView(figure: .front(Sex(rawValue: option.id) ?? .male), light: isOn ? 1 : 0) { _ in Theme.select }
                            .frame(height: Theme.Size.sexFigure)
                            .animation(Motion.fill, value: isOn)
                    }
                    .racked(2 + index)
                }
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
    }
}
