import SwiftUI

/// One answer card. A plain option centres its title; one with a subtitle reads left to right.
/// Chosen cards take the accent border and a check inside the card on the right. The text keeps
/// clear of that check: a centred title is inset by the same amount on both sides so it stays centred.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    /// Room for the check and its gap, so the text never runs under it.
    private var checkInset: CGFloat { Theme.Spacing.md + Theme.Spacing.lg + Theme.Spacing.xs }
    private var isCentred: Bool { option.subtitle == nil }

    var body: some View {
        Button(action: action) {
            VStack(alignment: isCentred ? .center : .leading, spacing: Theme.Spacing.xxs) {
                Text(option.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                if let subtitle = option.subtitle {
                    Text(subtitle)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .multilineTextAlignment(isCentred ? .center : .leading)
            .frame(maxWidth: .infinity, alignment: isCentred ? .center : .leading)
            .padding(.leading, isCentred ? checkInset : Theme.Spacing.md)
            .padding(.trailing, checkInset)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.optionHeight)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .overlay(alignment: .trailing) {
                CheckBadge(isOn: isSelected)
                    .padding(.trailing, Theme.Spacing.md)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
