import SwiftUI

/// Anything else worth remembering, in the person's own words.
struct NotesStep: View {
    @Bindable var draft: LogDraft
    @FocusState private var focused: Bool

    var body: some View {
        StepPage(question: "Anything else to note?", hint: "What you were doing, how you slept, how you feel now.") {
            TextField("Write a note", text: $draft.notes, axis: .vertical)
                .lineLimit(6...14)
                .font(Theme.Typeface.body)
                .focused($focused)
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.row)
                        .strokeBorder(focused ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
                .motion(Motion.quick, value: focused)
            Text("\(draft.notes.count) characters")
                .font(Theme.Typeface.small.monospacedDigit())
                .foregroundStyle(Theme.faint)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focused = false }
            }
        }
    }
}
