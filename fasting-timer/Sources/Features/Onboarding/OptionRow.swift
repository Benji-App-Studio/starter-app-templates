import SwiftUI

/// One answer as a glass row: the label, an optional detail, and a check when chosen.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(option.label)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                    if let detail = option.detail {
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.opacity)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.optionHeight)
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .glassEffect(
                .regular.tint(isSelected ? Theme.accent.opacity(Theme.Tint.selected) : nil).interactive(),
                in: .rect(cornerRadius: Theme.Radius.row)
            )
        }
        .buttonStyle(.plain)
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
