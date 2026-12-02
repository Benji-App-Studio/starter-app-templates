import SwiftUI

/// Answers as keys in two columns. The chosen key fills with the accent.
struct ChoiceGrid: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let question: OnboardingQuestion

    var body: some View {
        let answer = model.answer(question.id)
        // One column at accessibility text sizes so labels wrap instead of clipping.
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm),
            count: dynamicTypeSize.isAccessibilitySize ? 1 : 2
        )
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
