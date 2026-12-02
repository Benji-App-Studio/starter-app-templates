import SwiftUI

/// Where the day's line is written, in the journal's serif, on a faintly lifted patch of paper.
struct NoteField: View {
    @Binding var text: String
    let prompt: String
    var focus: FocusState<Bool>.Binding

    var body: some View {
        TextField(
            "Note",
            text: $text,
            prompt: Text(prompt).font(Theme.Typeface.prompt).foregroundStyle(Theme.muted),
            axis: .vertical
        )
        .font(Theme.Typeface.journal)
        .foregroundStyle(Theme.ink)
        .lineLimit(Theme.Size.noteMinLines...)
        .focused(focus)
        .padding(Theme.Spacing.md)
        .background(Theme.lifted.opacity(Theme.Opacity.writing), in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Size.hairline)
        }
        .accessibilityLabel("Note")
        .onChange(of: text) { _, new in
            if new.count > JournalConfig.noteLimit {
                text = String(new.prefix(JournalConfig.noteLimit))
            }
        }
    }
}
