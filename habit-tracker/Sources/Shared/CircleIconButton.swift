import SwiftUI

/// A round icon button at least 44 pt: header actions, steppers, close.
struct CircleIconButton: View {
    let symbol: String
    let label: String
    var filled = false
    var size: CGFloat = Theme.Size.tapTarget
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size * 0.4, weight: .bold))
                .foregroundStyle(filled ? Theme.onAccent : Theme.ink)
                .frame(width: size, height: size)
                .background(filled ? Theme.accent : Theme.surface, in: .circle)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
                .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
