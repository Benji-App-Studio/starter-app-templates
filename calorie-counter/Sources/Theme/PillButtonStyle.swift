import SwiftUI

/// A capsule button: padding, fill and optional outline sit inside the style, so the whole pill
/// takes the tap, not only its text. Presses dim and shrink slightly, with no overshoot.
struct PillButtonStyle: ButtonStyle {
    var fill: Color = Theme.surface
    var outline: Color = .clear
    var horizontalPadding: CGFloat = Theme.Spacing.md
    var minHeight: CGFloat = Theme.Size.target

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, horizontalPadding)
            .frame(minHeight: minHeight)
            .background(fill, in: .capsule)
            .overlay(Capsule().strokeBorder(outline))
            .contentShape(.capsule)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
