import SwiftUI

/// A round toolbar-style button used in custom headers (bell, back, close, share).
struct CircleIconButton: View {
    let symbol: String
    let label: String
    var tint: Color = Theme.ink
    /// A quiet fill on paper; pass `Theme.card` where the button sits on a grey or tinted page.
    var fill: Color = Theme.fill
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(.callout, weight: .medium))
                .dynamicTypeSize(...Theme.Size.circleSymbolType)
                .foregroundStyle(tint)
                .frame(width: Theme.Size.headerButton, height: Theme.Size.headerButton)
                .background(fill, in: .circle)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
