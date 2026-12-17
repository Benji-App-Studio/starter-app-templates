import SwiftUI

/// One answer in a list. Selected turns into a solid ember slab, like the reference, with a check on
/// multi-select rows and a radio on single-choice ones.
struct ChoiceRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    var showsCheck = false
    /// Single-choice rows show a radio instead of a check.
    var isRadio = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let symbol = option.symbol {
                    Image(systemName: symbol)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(isSelected ? Theme.onAccent : Theme.accent)
                        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                        .background(isSelected ? Theme.onAccent.opacity(0.18) : Theme.well,
                                    in: .rect(cornerRadius: Theme.Radius.small))
                        .accessibilityHidden(true)
                }
                Text(option.label)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if showsCheck {
                    Image(systemName: isSelected ? (isRadio ? "largecircle.fill.circle" : "checkmark.circle.fill") : "circle")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(isSelected ? Theme.onAccent : Theme.faint)
                        .contentTransition(.symbolEffect(.replace))
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.optionHeight)
            .background(isSelected ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
