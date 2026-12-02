import SwiftUI

/// A press response: a slight dim and scale-down, no spring overshoot. Reduce Motion keeps the dim only.
struct PressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? Theme.Opacity.pressedScale : 1)
            .opacity(configuration.isPressed ? Theme.Opacity.pressed : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
