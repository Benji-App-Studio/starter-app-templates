import SwiftUI

/// A round icon button at least 44 pt: header actions, steppers, close.
struct CircleIconButton: View {
    let symbol: String
    let label: String
    var filled = false
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(filled ? Theme.onAccent : Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(filled ? Theme.accent : Theme.paper, in: .circle)
                .contentShape(.circle)
                .accessibilityHidden(true)
                .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
