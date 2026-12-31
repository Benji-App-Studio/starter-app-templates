import SwiftUI

/// A grey row with an icon tile, a label and a chevron. Tapping it answers the question.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                OptionTile(option: option)
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.label)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    if let detail = option.detail {
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: isSelected ? "checkmark" : "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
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
