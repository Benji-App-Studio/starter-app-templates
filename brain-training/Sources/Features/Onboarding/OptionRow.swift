import SwiftUI

/// A tappable answer: optional symbol, title and subtitle. A picked row fills with the accent;
/// multi-choice rows also end in a check circle.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    var isMulti = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                if let symbol = option.symbol {
                    Image(systemName: symbol)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(isSelected ? Theme.onAccent : Theme.accent)
                        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                        .dynamicTypeSize(...Theme.denseTypeLimit)
                        .background(isSelected ? Theme.onAccent.opacity(0.12) : Theme.accentSoft,
                                    in: .rect(cornerRadius: Theme.Radius.small))
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(option.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                    if let subtitle = option.subtitle {
                        Text(subtitle)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(isSelected ? Theme.onAccent.opacity(0.75) : Theme.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                if isMulti {
                    check
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.optionHeight, alignment: .leading)
            .background(isSelected ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                    .opacity(isSelected ? 0 : 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .motion(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("option-\(option.id)")
    }

    /// Multi-choice rows end in a circle that fills with a tick, on the row's own colours.
    private var check: some View {
        ZStack {
            Circle()
                .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.selected)
                .opacity(isSelected ? 0 : 1)
            Circle()
                .fill(Theme.onAccent)
                .opacity(isSelected ? 1 : 0)
            Image(systemName: "checkmark")
                .font(.system(size: Theme.Size.check / 2, weight: .heavy))
                .foregroundStyle(Theme.accent)
                .opacity(isSelected ? 1 : 0)
        }
        .frame(width: Theme.Size.check, height: Theme.Size.check)
        .accessibilityHidden(true)
    }
}
