import SwiftUI

/// A press pushes the thing a little into the desk, at once, and lets it up again.
struct PressStyle: ButtonStyle {
    var depth: CGFloat = 0.97
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? depth : 1)
            .opacity(configuration.isPressed ? 0.75 : 1)
            .animation(configuration.isPressed ? .easeOut(duration: 0.08) : Motion.quick, value: configuration.isPressed)
    }
}
