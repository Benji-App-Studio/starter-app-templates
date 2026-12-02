import SwiftUI

/// The body of `PressStyle`, a view so it can read Reduce Motion.
struct PressedLabel: View {
    let label: ButtonStyleConfiguration.Label
    let isPressed: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        label
            .scaleEffect(isPressed && !reduceMotion ? Theme.Scale.pressed : 1)
            .opacity(isPressed ? Theme.Opacity.pressed : 1)
            .animation(Motion.press, value: isPressed)
    }
}
