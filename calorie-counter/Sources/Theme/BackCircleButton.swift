import SwiftUI

/// The round grey back button that sits at the bottom left of every quiz step.
struct BackCircleButton: View {
    let action: () -> Void

    var body: some View {
        Button("Back", systemImage: "arrow.left", action: action)
            .labelStyle(.iconOnly)
            .font(.system(.title3, design: .rounded).weight(.medium))
            .foregroundStyle(Theme.ink)
            .frame(width: Theme.Size.button, height: Theme.Size.button)
            .background(Theme.card, in: .circle)
            .contentShape(.circle)
            .buttonStyle(PressStyle())
    }
}
