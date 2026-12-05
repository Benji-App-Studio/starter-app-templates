import SwiftUI

/// For whole cards that open something: the card settles slightly while pressed.
struct CardPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.985 : 1)
            .brightness(configuration.isPressed ? -0.03 : 0)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
