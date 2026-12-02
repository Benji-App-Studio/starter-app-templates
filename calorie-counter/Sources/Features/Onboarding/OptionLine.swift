import SwiftUI

/// One answer printed as a label line: a check box, the answer and what it means, and its kcal
/// figure in the right column.
struct OptionLine: View {
    let option: OnboardingOption
    let figure: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                    .font(Theme.Typeface.headline.weight(.heavy))
                    .foregroundStyle(isSelected ? Theme.ink : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(option.label)
                        .font(Theme.Typeface.headline.weight(isSelected ? .heavy : .semibold))
                        .foregroundStyle(Theme.ink)
                    if let detail = option.detail {
                        Text(detail)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let figure {
                    Text(figure)
                        .font(Theme.Typeface.grams.weight(isSelected ? .bold : .regular))
                        .foregroundStyle(isSelected ? Theme.ink : Theme.secondary)
                        .accessibilityLabel("\(figure) kilocalories")
                }
            }
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.sm)
            .overlay(alignment: .bottom) {
                LabelRule(color: Theme.hairline)
            }
        }
        .buttonStyle(RowPressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
