import SwiftUI

/// A round translucent control under the orb (pause, stop, vibration).
struct RoundControl: View {
    let symbol: String
    let label: String
    var size: CGFloat = Theme.Size.control
    var filled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size * 0.36, weight: .semibold))
                .contentTransition(.symbolEffect(.replace))
                .foregroundStyle(filled ? Theme.Dusk.onLight : Theme.Dusk.ink)
                .frame(width: size, height: size)
                .background(filled ? Color.white : Theme.Dusk.card, in: .circle)
                .overlay { Circle().strokeBorder(Theme.Dusk.cardStroke, lineWidth: filled ? 0 : 1) }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
