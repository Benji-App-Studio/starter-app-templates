import SwiftData
import SwiftUI

/// The dial, the tags and the note. Today and the day sheet share it. The face starts in the
/// middle; Save stays disabled until it has been moved (or the day already had a mood).
struct CheckInEditor: View {
    let day: String
    let existing: CheckIn?
    let prompt: NotePrompt
    let saveTitle: String
    /// The mood the screen behind should be washed with; nil until the face is moved.
    @Binding var wash: Mood?
    var onNoteFocus: () -> Void = {}
    let onSaved: () -> Void

    @Environment(\.modelContext) private var context
    @State private var progress: Double
    @State private var touched: Bool
    @State private var tags: Set<String>
    @State private var noteKind: NoteKind
    @State private var note: String
    @FocusState private var noteFocused: Bool

    init(
        day: String,
        existing: CheckIn?,
        prompt: NotePrompt,
        saveTitle: String,
        wash: Binding<Mood?>,
        onNoteFocus: @escaping () -> Void = {},
        onSaved: @escaping () -> Void
    ) {
        self.day = day
        self.existing = existing
        self.prompt = prompt
        self.saveTitle = saveTitle
        _wash = wash
        self.onNoteFocus = onNoteFocus
        self.onSaved = onSaved
        _progress = State(initialValue: existing?.mood.progress ?? Mood.okay.progress)
        _touched = State(initialValue: existing != nil)
        _tags = State(initialValue: Set(existing?.tags ?? []))
        _noteKind = State(initialValue: existing?.noteKind ?? prompt.defaultKind)
        _note = State(initialValue: existing?.note ?? "")
    }

    private var mood: Mood? { touched ? Mood(progress: progress) : nil }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            VStack(spacing: Theme.Spacing.xs) {
                MoodDial(progress: $progress)
                MoodReadout(mood: mood, hint: touched ? "Drag the face to change it" : "Awful on the left, great on the right")
            }

            TagPicker(selection: $tags, tint: mood.map(Theme.mood) ?? Theme.accent)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                SectionLabel(title: "A line about today")
                NoteKindSwitch(selection: $noteKind)
                NoteField(text: $note, prompt: prompt.placeholder(for: noteKind), focus: $noteFocused)
                    .padding(.top, Theme.Spacing.xxs)
            }

            PrimaryButton(title: saveTitle, isEnabled: touched, action: save)
                .id(CheckInEditor.saveAnchor)
        }
        .onAppear { wash = mood }
        .onChange(of: progress) {
            if !touched { touched = true }
        }
        .onChange(of: mood) { _, new in wash = new }
        .onChange(of: noteFocused) { _, focused in
            if focused { onNoteFocus() }
        }
    }

    /// Scroll target that brings the note and Save above the keyboard.
    static let saveAnchor = "check-in-save"

    private func save() {
        guard let mood else { return }
        noteFocused = false
        context.saveCheckIn(day: day, mood: mood, note: note, noteKind: noteKind, tags: Array(tags))
        onSaved()
    }
}
