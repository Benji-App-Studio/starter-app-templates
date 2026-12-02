import SwiftUI

/// A press response for buttons and rows: a slight dim, no scale and no overshoot.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? Theme.Opacity.pressed : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
