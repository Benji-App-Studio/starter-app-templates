import SwiftUI

/// A large outlined circle with a word inside ("breast milk", "dirty"). Filled teal when chosen.
struct WordCircle: View {
    let title: String
    let isOn: Bool
    let action: () -> Void
    @ScaledMetric(relativeTo: .callout) private var size: CGFloat = 78

    var body: some View {
        Button(action: action) {
            Text(title.lowercased())
                .font(Theme.Typeface.callout.weight(.medium))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                .padding(Theme.Spacing.xs)
                .frame(width: size, height: size)
                .background(isOn ? Theme.accent : Theme.surface, in: .circle)
                .overlay { Circle().strokeBorder(isOn ? .clear : Theme.ink.opacity(0.7), lineWidth: 1) }
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
    }
}
