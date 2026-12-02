import SwiftUI

/// A press response: a slight dim and scale-down, no spring overshoot.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Theme.Opacity.pressedScale : 1)
            .opacity(configuration.isPressed ? Theme.Opacity.pressed : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
