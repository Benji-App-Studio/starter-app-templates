import SwiftUI

/// A press response: a slight dim and scale-down, no overshoot.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Theme.Press.scale : 1)
            .opacity(configuration.isPressed ? Theme.Press.opacity : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
