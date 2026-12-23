import SwiftUI

/// Anything else worth remembering, in the person's own words. The small notebook picture steps
/// aside while the keyboard is up so the field keeps its room.
struct NotesStep: View {
    @Bindable var draft: LogDraft
    /// Owned by the log flow, which hides its footer while the keyboard is up.
    var focused: FocusState<Bool>.Binding

    var body: some View {
        StepPage(question: "Anything else to note?", hint: "What you were doing, how you slept, how you feel now.") {
            if !focused.wrappedValue {
                Image(decorative: "spot-notes")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.tileArt, height: Theme.Size.tileArt)
                    .frame(maxWidth: .infinity)
                    .transition(.opacity)
            }
            TextField("Write a note", text: $draft.notes, axis: .vertical)
                .lineLimit(6...14)
                .font(Theme.Typeface.body)
                .focused(focused)
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.row)
                        .strokeBorder(focused.wrappedValue ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
                .motion(Motion.quick, value: focused.wrappedValue)
            Text("\(draft.notes.count) characters")
                .font(Theme.Typeface.small.monospacedDigit())
                .foregroundStyle(Theme.faint)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focused.wrappedValue = false }
            }
        }
    }
}
