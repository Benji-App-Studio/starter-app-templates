import SwiftUI

/// A grey row with an icon tile, a label and a chevron. Tapping it answers the question.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    /// Trailing symbol when not selected; nil for a row that only shows a fact.
    var accessory: String? = "chevron.right"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                OptionTile(option: option)
                Text(option.label)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let symbol = isSelected ? "checkmark" : accessory {
                    Image(systemName: symbol)
                        .font(.subheadline.weight(isSelected ? .bold : .regular))
                        .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                        .contentTransition(.symbolEffect(.replace))
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.optionRow)
            .background(isSelected ? Theme.accentSoft : Theme.field, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(Theme.accent, lineWidth: isSelected ? 1.5 : 0)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .haptic(.selection, trigger: isSelected) { _, new in new }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
