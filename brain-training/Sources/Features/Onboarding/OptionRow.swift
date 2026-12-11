import SwiftUI

/// A tappable answer: optional symbol, title and subtitle, and a ring (single) or square (multi)
/// check.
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
                        .background(isSelected ? Theme.accent : Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.small))
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(option.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    if let subtitle = option.subtitle {
                        Text(subtitle)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                CheckMark(isOn: isSelected, isSquare: isMulti)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.optionHeight, alignment: .leading)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .motion(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("option-\(option.id)")
    }
}
