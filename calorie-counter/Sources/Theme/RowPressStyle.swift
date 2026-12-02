import SwiftUI

/// A press response for full-width label rows: the row dims, nothing scales.
/// Also keeps several buttons inside one `List` row from firing together.
struct RowPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.55 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
