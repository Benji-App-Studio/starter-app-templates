import SwiftUI

/// One editable checklist line in the task sheet.
struct SubtaskField: View {
    @Binding var subtask: Subtask
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "square")
                .foregroundStyle(Theme.muted)
            TextField("Subtask", text: $subtask.title)
                .font(Theme.Typeface.body)
                .submitLabel(.done)
            Button(action: onDelete) {
                Image(systemName: "xmark")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Remove subtask")
        }
        .padding(.leading, Theme.Spacing.md)
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
    }
}
