import SwiftUI

/// A two-option question shown as two square cards side by side (single select).
struct SquarePair: View {
    @Environment(AppModel.self) private var model
    let question: OnboardingQuestion
    var glyphsAreSymbols = true

    var body: some View {
        let selected = model.answer(question.id)
        HStack(spacing: Theme.Spacing.md) {
            ForEach(question.options) { option in
                SquareChoiceCard(
                    title: option.label,
                    glyph: option.symbol ?? "",
                    isSymbol: glyphsAreSymbols,
                    isSelected: selected == option.id
                ) {
                    model.setAnswer(option.id, for: question.id)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selected)
    }
}
