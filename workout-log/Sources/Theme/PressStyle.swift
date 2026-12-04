import SwiftUI

/// Plain press feedback for text buttons and icons: dims while held.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? Theme.Opacity.pressed : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
