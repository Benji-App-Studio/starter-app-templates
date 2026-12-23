import SwiftUI

/// A press response: a slight dim and scale-down, no spring overshoot. Under Reduce Motion it only dims.
struct PressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? Motion.pressScale : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
