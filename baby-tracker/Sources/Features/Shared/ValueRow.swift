import SwiftUI

/// A tappable row that shows a value, or "Add" in teal when empty, with a chevron.
struct ValueRow: View {
    let label: String
    let value: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            FormRow(label: label) {
                Text(value ?? "Add")
                    .font(Theme.Typeface.body.weight(value == nil ? .semibold : .regular))
                    .foregroundStyle(value == nil ? Theme.accent : Theme.secondary)
                    .monospacedDigit()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
