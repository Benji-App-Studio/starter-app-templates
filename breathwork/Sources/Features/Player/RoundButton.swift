import SwiftUI

/// A small round button in the corner of the player.
struct RoundButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .background(Theme.ink.opacity(0.09), in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel(label)
    }
}
