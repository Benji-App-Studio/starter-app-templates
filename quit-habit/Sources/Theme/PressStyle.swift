import SwiftUI

/// A press response: a slight dim and scale-down, no overshoot. Under Reduce Motion only the dim.
struct PressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? Theme.Scale.pressed : 1)
            .opacity(configuration.isPressed ? Theme.Fade.pressed : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
