import SwiftUI

/// A round choice with a drawing and its name: milk, wet or dirty, meals, moods, routines.
struct ChoiceCircle: View {
    let title: String
    let icon: String
    let isOn: Bool
    var size: CGFloat = Theme.Size.choice
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                ArtIcon(name: icon, size: size * 0.66)
                    .frame(width: size, height: size)
                    .background(isOn ? Theme.accent.opacity(0.14) : Theme.raised.opacity(0.5), in: .circle)
                    .overlay { ChoiceRing(shape: Circle(), isOn: isOn) }
                Text(title)
                    .font(Theme.Typeface.caption.weight(isOn ? .semibold : .regular))
                    .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .frame(minWidth: size + 8)
            // Several stand beside each other: past this size their names would be cut.
            .dynamicTypeSize(...Theme.Typeface.limit)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
    }
}
