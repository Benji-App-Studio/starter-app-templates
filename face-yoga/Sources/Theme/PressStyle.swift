import SwiftUI

/// Pressed state for every custom tappable surface: a slight scale and dim, then back.
struct PressStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Theme.Press.scale : 1)
            .opacity(isEnabled ? (configuration.isPressed ? Theme.Press.opacity : 1) : Theme.disabledOpacity)
            .animation(Motion.press, value: configuration.isPressed)
    }
}
