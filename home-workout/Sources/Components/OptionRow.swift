import SwiftUI

/// One answer: an optional symbol, a title and subtitle, and a check. Selected rows take the red
/// wash and border, so the choice reads without relying on color alone (the check fills too).
struct OptionRow: View {
    let title: String
    var subtitle: String?
    var symbol: String?
    let isSelected: Bool
    var isSquare = false
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let symbol, !typeSize.isAccessibilitySize {
                    Image(systemName: symbol)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
                        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                        .background(isSelected ? Theme.surface : Theme.well, in: .circle)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    if let subtitle {
                        Text(subtitle)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                CheckMark(isOn: isSelected, isSquare: isSquare)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.optionHeight)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? Theme.Stroke.selected : 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
