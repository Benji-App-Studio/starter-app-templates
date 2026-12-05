import SwiftUI

/// The round check on selectable rows and cards: an empty ring when off, a filled circle with a
/// check when on. `inverted` draws it white for rows that turn solid pink when selected.
struct CheckMark: View {
    let isOn: Bool
    var inverted = false

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(inverted ? Theme.onAccent.opacity(0.7) : Theme.hairline, lineWidth: Theme.Stroke.selected)
                .opacity(isOn ? 0 : 1)
            Circle()
                .fill(inverted ? Theme.onAccent : Theme.accent)
                .opacity(isOn ? 1 : 0)
            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(inverted ? Theme.accent : Theme.onAccent)
                .opacity(isOn ? 1 : 0)
        }
        .frame(width: Theme.Size.check, height: Theme.Size.check)
        .animation(Motion.quick, value: isOn)
        .accessibilityHidden(true)
    }
}
