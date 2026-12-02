import SwiftUI

/// A button drawn as a key on the board. Selected keys fill with the accent.
struct KeyButtonStyle: ButtonStyle {
    var isSelected = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
            .key(fill: isSelected ? Theme.accent : Theme.surface, isPressed: configuration.isPressed)
            .animation(Motion.quick, value: configuration.isPressed)
            .animation(Motion.step, value: isSelected)
    }
}
