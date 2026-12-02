import SwiftUI

/// A press response for plain text buttons: a slight dim, no movement.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
