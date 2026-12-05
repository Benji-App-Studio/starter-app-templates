import SwiftUI

/// A short journal entry: date, an optional title and the writing itself.
struct JournalForm: View {
    @Bindable var draft: LogDraft

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            FormGroup {
                DateRow(label: "Date", date: $draft.start)
                FormRow(label: "Title") {
                    TextField("Optional", text: $draft.title)
                        .multilineTextAlignment(.trailing)
                }
            }
            NotesField(label: "Today", text: $draft.notes, minLines: 8)
        }
    }
}
