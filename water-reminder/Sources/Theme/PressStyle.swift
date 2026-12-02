import SwiftUI

/// A press response: a slight dim and scale-down, no spring overshoot. Under Reduce Motion only the
/// dim remains.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PressedLabel(label: configuration.label, isPressed: configuration.isPressed)
    }
}
