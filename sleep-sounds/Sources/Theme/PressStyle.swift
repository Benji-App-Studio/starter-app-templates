import SwiftUI

/// A press response: a slight dim and scale-down, no overshoot. The label is at least 44 pt each
/// way and its whole rectangle takes the tap, so small text and icon buttons keep a full target.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
            .scaleEffect(configuration.isPressed ? Theme.Press.scale : 1)
            .opacity(configuration.isPressed ? Theme.Press.opacity : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
