import SwiftUI

/// The commit of a set: a 44 pt cell that fills amber with a check. No pop; the row tint and the
/// haptic carry the moment.
struct CheckCell: View {
    let isDone: Bool
    let setNumber: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "checkmark")
                .font(.body.weight(.bold))
                .foregroundStyle(isDone ? Theme.onAccent : Theme.muted)
                .frame(width: Theme.Size.checkColumn, height: Theme.Size.checkColumn)
                .background(isDone ? Theme.accent : Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.table)
                        .strokeBorder(isDone ? Theme.accent : Theme.hairline, lineWidth: Theme.Line.hairline)
                }
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Set \(setNumber) done")
        .accessibilityAddTraits(isDone ? [.isSelected] : [])
    }
}
