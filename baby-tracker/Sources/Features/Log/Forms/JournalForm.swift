import SwiftUI

/// A short journal entry: the writing first, an optional title, then when.
struct JournalForm: View {
    @Bindable var draft: LogDraft

    var body: some View {
        FormGroup {
            FormField(label: "Entry", text: $draft.notes, lines: 6...40)
            FormField(label: "Title", placeholder: "Optional", text: $draft.title)
            LogDateRow(label: "Time", date: $draft.start)
        }
    }
}
