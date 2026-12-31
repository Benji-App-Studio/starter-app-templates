import SwiftUI

/// A press response: the control sinks a little and comes back without overshoot.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Motion.pressScale : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
