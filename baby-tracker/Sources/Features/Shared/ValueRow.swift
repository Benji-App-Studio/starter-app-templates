import SwiftUI

/// A tappable row that shows its value in SF on the right, or a plain "Add" while it is empty.
struct ValueRow: View {
    let label: String
    let value: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            FormRow(label: label) {
                Text(value ?? "Add")
                    .font(Theme.Typeface.callout.weight(value == nil ? .medium : .regular))
                    .foregroundStyle(value == nil ? Theme.ink : Theme.secondary)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.muted)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: value)
    }
}
