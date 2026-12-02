import SwiftUI

/// A press response: a slight dim and scale-down, no spring overshoot. With Reduce Motion only the
/// dim remains.
struct PressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? Theme.Press.scale : 1)
            .opacity(configuration.isPressed ? Theme.Press.opacity : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
