import SwiftUI

/// A press answers by dimming, nothing else moves.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.55 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
