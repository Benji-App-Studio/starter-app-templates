import SwiftUI

/// The answers of a list question as option cards, saved straight into `AppModel.answers`.
/// Single select keeps a tapped card selected; multi select toggles it and shows round checks.
struct ChoiceList: View {
    @Environment(AppModel.self) private var model
    let question: OnboardingQuestion
    /// Called after a pick with the new stored value.
    var onPick: (String) -> Void = { _ in }

    var body: some View {
        let selected = OnboardingAnswers.list(model.answer(question.id))
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(question.options) { option in
                OptionCard(
                    title: option.label,
                    detail: option.detail,
                    trailing: option.trailing,
                    symbol: option.symbol,
                    isSelected: selected.contains(option.id),
                    showsCheck: question.isMulti
                ) {
                    pick(option.id, selected: selected)
                }
            }
            if let footnote = question.footnote {
                Text(footnote)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.top, Theme.Spacing.xs)
            }
        }
        .sensoryFeedback(.selection, trigger: model.answer(question.id))
    }

    private func pick(_ id: String, selected: [String]) {
        let value = question.isMulti ? OnboardingAnswers.toggling(id, in: selected) : id
        model.setAnswer(value, for: question.id)
        onPick(value)
    }
}
