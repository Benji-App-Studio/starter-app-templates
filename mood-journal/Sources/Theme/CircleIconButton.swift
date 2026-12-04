import SwiftUI

/// A round toolbar-style button used in custom headers (bell, back, close, share).
struct CircleIconButton: View {
    let symbol: String
    let label: String
    var tint: Color = Theme.ink
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.card, in: .circle)
                .shadow(color: Theme.shadow, radius: 6, y: 2)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
