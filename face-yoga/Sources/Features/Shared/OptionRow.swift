import SwiftUI

/// One answer: an icon or a picture, the title and subtitle, and a check. Selected rows take the
/// accent wash and border.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    var isSquare = false
    /// Tap-to-advance questions show no check until an answer is picked.
    var showsCheck = true
    /// Size of the leading picture or icon. Questions that mix both use the picture size for all.
    var leadingSize: CGFloat = Theme.Size.iconWell
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let art = option.art {
                    Image(decorative: art)
                        .resizable()
                        .scaledToFill()
                        .frame(width: leadingSize, height: leadingSize)
                        .clipShape(.circle)
                        .accessibilityHidden(true)
                } else if option.symbol != nil || option.icon != nil {
                    IconWell(symbol: option.symbol ?? "circle", art: option.icon, tint: option.tint, size: leadingSize)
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
                if showsCheck || isSelected {
                    CheckMark(isOn: isSelected, isSquare: isSquare)
                }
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
