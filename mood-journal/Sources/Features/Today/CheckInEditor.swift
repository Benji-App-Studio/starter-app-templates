import SwiftData
import SwiftUI

/// The dial, the tags and the note. Today and the day sheet share it. The face starts in the
/// middle; Save stays disabled until a mood is picked (or the day already had one).
///
/// Every change is kept as a draft for the day (`DraftStore`), so leaving the tab, swiping the day
/// sheet away or quitting the app never loses words; saving clears it.
struct CheckInEditor: View {
    let day: String
    let existing: CheckIn?
    let prompt: NotePrompt
    let saveTitle: String
    /// The mood the screen behind should be washed with; nil until a mood is picked.
    @Binding var wash: Mood?
    var onNoteFocus: () -> Void = {}
    let onSaved: () -> Void

    @Environment(\.modelContext) private var context
    @State private var progress: Double
    @State private var touched: Bool
    @State private var tags: Set<String>
    @State private var noteKind: NoteKind
    @State private var note: String
    @State private var restored = false
    @State private var saveFailed = false
    @FocusState private var noteFocused: Bool
    /// The day as it stands in the store (or empty), so an unchanged editor keeps no draft.
    private let baseline: CheckInDraft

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
        let kind = existing?.noteKind ?? prompt.defaultKind
        baseline = CheckInDraft(score: existing?.score, tags: existing?.tags ?? [], noteKindRaw: kind.rawValue, note: existing?.note ?? "")
        _progress = State(initialValue: existing?.mood.progress ?? Mood.okay.progress)
        _touched = State(initialValue: existing != nil)
        _tags = State(initialValue: Set(existing?.tags ?? []))
        _noteKind = State(initialValue: kind)
        _note = State(initialValue: existing?.note ?? "")
    }

    private var mood: Mood? { touched ? Mood(progress: progress) : nil }

    private var draft: CheckInDraft {
        CheckInDraft(score: mood?.rawValue, tags: tags.sorted(), noteKindRaw: noteKind.rawValue, note: note)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            VStack(spacing: Theme.Spacing.xs) {
                MoodDial(progress: $progress, valueLabel: touched ? nil : "Not chosen yet") { _ in
                    touched = true
                }
                MoodReadout(mood: mood, hint: touched ? "Tap or drag to change it" : "Tap a mood on the arc, or drag the face")
            }

            TagPicker(selection: $tags, tint: mood.map(Theme.mood) ?? Theme.accent)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                SectionLabel(title: "A line about today", detail: note != baseline.note ? "Draft kept" : nil)
                NoteKindSwitch(selection: $noteKind)
                NoteField(text: $note, prompt: prompt.placeholder(for: noteKind), focus: $noteFocused)
                    .padding(.top, Theme.Spacing.xxs)
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                PrimaryButton(title: saveTitle, isEnabled: touched, action: save)
                if saveFailed {
                    Label("This day could not be saved. Your words are kept as a draft, so try Save again.", systemImage: "exclamationmark.circle")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity)
                }
            }
            .id(CheckInEditor.saveAnchor)
            .animation(Motion.quick, value: saveFailed)
        }
        .onAppear(perform: restoreDraft)
        .onChange(of: progress) {
            if !touched { touched = true }
        }
        .onChange(of: mood) { _, new in wash = new }
        .onChange(of: draft) { _, new in keep(new) }
        .onChange(of: noteFocused) { _, focused in
            if focused { onNoteFocus() }
        }
    }

    /// Scroll target that brings the note and Save above the keyboard.
    static let saveAnchor = "check-in-save"

    /// Picks up where the person left off, once per editor.
    private func restoreDraft() {
        if !restored {
            restored = true
            if let saved = DraftStore.draft(for: day), saved != baseline {
                if let score = saved.score {
                    progress = Mood(score: score).progress
                    touched = true
                }
                tags = Set(saved.tags)
                noteKind = NoteKind(rawValue: saved.noteKindRaw) ?? noteKind
                note = saved.note
            }
        }
        wash = mood
    }

    private func keep(_ draft: CheckInDraft) {
        if draft == baseline {
            DraftStore.clear(day)
        } else {
            DraftStore.save(draft, for: day)
        }
    }

    private func save() {
        guard let mood else { return }
        noteFocused = false
        do {
            try context.saveCheckIn(day: day, mood: mood, note: note, noteKind: noteKind, tags: Array(tags))
            DraftStore.clear(day)
            saveFailed = false
            onSaved()
        } catch {
            saveFailed = true
        }
    }
}
