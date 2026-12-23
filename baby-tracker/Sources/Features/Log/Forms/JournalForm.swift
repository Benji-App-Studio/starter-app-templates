import SwiftUI

/// A short journal entry: the writing first, an optional title, then when.
struct JournalForm: View {
    @Bindable var draft: LogDraft

    var body: some View {
        FormGroup {
            NotesField(label: "Entry", text: $draft.notes, minLines: 6)
            LabeledTextRow(label: "Title", placeholder: "Optional", text: $draft.title)
            LogDateRow(label: "Time", date: $draft.start)
        }
    }
}
