import SwiftUI

/// The Notes box at the bottom of every form.
struct NotesField: View {
    var label = "Notes"
    @Binding var text: String
    var minLines = 3

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(label)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.secondary)
            TextField("Add a note", text: $text, axis: .vertical)
                .lineLimit(minLines...12)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        }
    }
}
