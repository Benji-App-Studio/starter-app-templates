import SwiftUI

/// Like `PressStyle`, but a disabled primary button keeps full opacity because its fill already
/// says so.
struct PrimaryPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Theme.Press.scale : 1)
            .opacity(configuration.isPressed ? Theme.Press.opacity : 1)
            .animation(Motion.press, value: configuration.isPressed)
    }
}
