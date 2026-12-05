import SwiftUI

/// A round picker button with an icon and a label under it: breast milk or formula, wet or dirty, meals, moods.
struct ChoiceCircle: View {
    let title: String
    let icon: String
    let usesSymbol: Bool
    let isOn: Bool
    var size: CGFloat = Theme.Size.choice
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                ZStack {
                    Circle()
                        .fill(isOn ? Theme.accent.opacity(0.14) : Theme.surface)
                    Circle()
                        .strokeBorder(isOn ? Theme.accent : Theme.hairline, lineWidth: isOn ? 2.5 : 1)
                    if usesSymbol {
                        Image(systemName: icon)
                            .font(.system(size: size * 0.36, weight: .medium))
                            .foregroundStyle(isOn ? Theme.accent : Theme.secondary)
                    } else {
                        ArtIcon(name: icon, size: size * 0.66)
                    }
                }
                .frame(width: size, height: size)
                .scaleEffect(isOn ? 1.04 : 1)
                Text(title)
                    .font(Theme.Typeface.caption.weight(isOn ? .semibold : .regular))
                    .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(minWidth: size + 8)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
    }
}
