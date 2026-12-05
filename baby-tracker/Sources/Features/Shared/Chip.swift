import SwiftUI

/// A selectable pill: filled teal when on, outlined when off.
struct Chip: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                        .transition(.opacity.combined(with: .scale(scale: 0.6)))
                }
                Text(title)
            }
            .font(Theme.Typeface.callout.weight(.medium))
            .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: 38)
            .background(isOn ? Theme.accent : Theme.surface, in: .capsule)
            .overlay { Capsule().strokeBorder(isOn ? .clear : Theme.hairline, lineWidth: 1) }
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
    }
}
