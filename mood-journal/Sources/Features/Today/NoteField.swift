import SwiftUI

/// Where the day's line is written, in the journal's serif, on a faintly lifted patch of paper.
/// Return starts a new line, so Done sits above the keyboard. Near the limit a count appears under
/// the field, and at the limit it says so instead of silently dropping letters.
struct NoteField: View {
    @Binding var text: String
    let prompt: String
    var focus: FocusState<Bool>.Binding

    private var limit: Int { JournalConfig.noteLimit }
    private var atLimit: Bool { text.count >= limit }
    private var showsCount: Bool { text.count >= limit - Theme.Size.noteCountFrom }

    var body: some View {
        VStack(alignment: .trailing, spacing: Theme.Spacing.xs) {
            TextField(
                "Note",
                text: $text,
                prompt: Text(prompt).font(Theme.Typeface.prompt).foregroundStyle(Theme.secondary),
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
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focus.wrappedValue = false }
                        .font(Theme.Typeface.headline)
                }
            }

            if showsCount {
                Text(atLimit
                     ? "\(limit.formatted()) of \(limit.formatted()) characters, the most a day keeps"
                     : "\(text.count.formatted()) of \(limit.formatted()) characters")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(atLimit ? Theme.ink : Theme.secondary)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: showsCount)
        .onChange(of: text) { _, new in
            guard new.count > limit else { return }
            text = String(new.prefix(limit))
            AccessibilityNotification.Announcement("That is the \(limit.formatted())-character limit for a day").post()
        }
    }
}
