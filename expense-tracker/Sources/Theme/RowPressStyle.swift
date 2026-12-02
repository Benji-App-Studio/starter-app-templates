import SwiftUI

/// For ledger rows and keys: the line behind the content darkens a touch while pressed, like a
/// finger resting on the paper.
struct RowPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Theme.pressed : .clear)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
