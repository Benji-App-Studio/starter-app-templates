import SwiftUI

/// One answer: its label (and a second line, like pounds), with a drop on the right that fills
/// when chosen.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(option.label)
                        .font(Theme.Typeface.body.weight(isSelected ? .semibold : .regular))
                        .foregroundStyle(Theme.ink)
                    if let detail = option.detail {
                        Text(detail)
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: isSelected ? "drop.fill" : "drop")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.Size.hit)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .sensoryFeedback(.selection, trigger: isSelected) { _, new in new }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
