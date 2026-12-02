import SwiftUI

/// A question's options as plain rows split by hairlines. Picking one saves the answer at once,
/// so the goal above updates before Continue.
struct OptionList: View {
    let question: OnboardingQuestion

    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 0) {
            ForEach(question.options) { option in
                OptionRow(option: option, isSelected: model.answer(question.id) == option.id) {
                    model.answers[question.id] = option.id
                }
                if option.id != question.options.last?.id {
                    Divider()
                        .overlay(Theme.hairline)
                }
            }
        }
    }
}
