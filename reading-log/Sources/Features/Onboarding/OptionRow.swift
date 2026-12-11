import SwiftUI

/// One answer card. A plain option centres its title; one with a subtitle reads left to right.
/// Chosen cards take the accent border and a check on the top corner, as in the reference.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: option.subtitle == nil ? .center : .leading, spacing: Theme.Spacing.xxs) {
                Text(option.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                if let subtitle = option.subtitle {
                    Text(subtitle)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .multilineTextAlignment(option.subtitle == nil ? .center : .leading)
            .frame(maxWidth: .infinity, alignment: option.subtitle == nil ? .center : .leading)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.optionHeight)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .overlay(alignment: .topTrailing) {
                CheckBadge(isOn: isSelected)
                    .offset(x: Theme.Spacing.xs, y: -Theme.Spacing.xs)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
