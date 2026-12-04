import SwiftUI

/// Cards and option rows: settle to 0.97 while held (none under Reduce Motion), then spring back.
struct CardPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? Motion.pressScale : 1)
            .opacity(configuration.isPressed && reduceMotion ? Theme.Opacity.pressed : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
