import SwiftUI

/// One answer: an optional symbol, the title and subtitle, and a check. Selected rows take the
/// accent wash and border.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    var isSquare = false
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let symbol = option.symbol, !typeSize.isAccessibilitySize {
                    Image(systemName: symbol)
                        .font(.body.weight(.medium))
                        .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
                        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                        .background(isSelected ? Theme.surface : Theme.well, in: .circle)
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
                .frame(maxWidth: .infinity, alignment: .leading)
                CheckMark(isOn: isSelected, isSquare: isSquare)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.optionHeight)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
