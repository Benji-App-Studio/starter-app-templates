import SwiftUI

/// The check on an option: an empty ring that fills with the accent and draws a tick when chosen.
struct CheckMark: View {
    let isOn: Bool
    var isSquare = false

    var body: some View {
        ZStack {
            shape.fill(isOn ? Theme.accent : Theme.clear)
            shape.strokeBorder(isOn ? Theme.accent : Theme.track, lineWidth: Theme.Stroke.selected)
            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.onAccent)
                .opacity(isOn ? 1 : 0)
                .scaleEffect(isOn ? 1 : 0.6)
        }
        .frame(width: Theme.Size.check, height: Theme.Size.check)
        .animation(Motion.quick, value: isOn)
        .accessibilityHidden(true)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: isSquare ? Theme.Radius.small : Theme.Size.check / 2)
    }
}
