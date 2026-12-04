import SwiftUI

/// The commit of a set: a round 44 pt cell that turns success green with a check. No pop; the row
/// tint and the haptic carry the moment.
struct CheckCell: View {
    let isDone: Bool
    let setNumber: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "checkmark")
                .font(Theme.Icon.check)
                .foregroundStyle(isDone ? Theme.onAccent : Theme.muted)
                .frame(width: Theme.Size.checkColumn - Theme.Spacing.xxs, height: Theme.Size.checkColumn - Theme.Spacing.xxs)
                .background(isDone ? Theme.success : Theme.raised, in: .circle)
                .overlay {
                    Circle().strokeBorder(isDone ? Theme.success : Theme.hairline, lineWidth: Theme.Line.hairline)
                }
                .frame(width: Theme.Size.checkColumn, height: Theme.Size.checkColumn)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Set \(setNumber) done")
        .accessibilityValue(isDone ? "Checked" : "Not checked")
        .accessibilityAddTraits(isDone ? [.isSelected] : [])
        .accessibilityHint(isDone ? "Double-tap to uncheck it." : "Double-tap to check it off and start the rest timer.")
    }
}
