import SwiftData
import SwiftUI

/// Makes a workout or changes one: its name, its moves and their order. Nothing is saved before
/// Save, and leaving with changes asks first.
struct OwnWorkoutEditor: View {
    /// The workout to change, or nil for a new one.
    var editing: OwnWorkout?
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var title = ""
    @State private var exercises: [Exercise] = []
    @State private var showsPicker = false
    @State private var confirmsDiscard = false
    @FocusState private var nameIsFocused: Bool

    init(editing: OwnWorkout? = nil) {
        self.editing = editing
        _title = State(initialValue: editing?.title ?? "")
        _exercises = State(initialValue: editing?.exercises ?? [])
    }

    private var isChanged: Bool {
        title != (editing?.title ?? "") || exercises != (editing?.exercises ?? [])
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Name") {
                    TextField("Name", text: $title, prompt: Text(OwnWorkout.defaultTitle))
                        .focused($nameIsFocused)
                        .submitLabel(.done)
                }
                .listRowBackground(Theme.surface)
                Section {
                    ForEach(exercises) { exercise in
                        row(exercise)
                    }
                    .onMove { exercises.move(fromOffsets: $0, toOffset: $1) }
                    .onDelete { exercises.remove(atOffsets: $0) }
                    // A button, because a navigation link is off while a list is in edit mode.
                    Button { showsPicker = true } label: {
                        Label(exercises.isEmpty ? "Add moves" : "Add or remove moves", systemImage: "plus.circle.fill")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.accent)
                    }
                } header: {
                    Text("Moves")
                } footer: {
                    Text(summary)
                }
                .listRowBackground(Theme.surface)
            }
            // The handles to drag are always there, so the order is easy to change.
            .environment(\.editMode, .constant(.active))
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .background(Theme.background)
            .animation(Motion.step, value: exercises)
            .navigationDestination(isPresented: $showsPicker) { MovePicker(exercises: $exercises) }
            .navigationTitle(editing == nil ? "New workout" : "Edit workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if isChanged { confirmsDiscard = true } else { dismiss() }
                    }
                    .confirmationDialog("Leave without saving?", isPresented: $confirmsDiscard, titleVisibility: .visible) {
                        Button("Discard changes", role: .destructive) { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(exercises.isEmpty)
                }
            }
        }
        .interactiveDismissDisabled(isChanged)
    }

    private func row(_ exercise: Exercise) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            // At the largest text the name needs the width between the two controls.
            if !typeSize.isAccessibilitySize {
                PartnerArt(partner: model.partner, pose: exercise.rawValue, stage: false)
                    .frame(width: 44, height: 44)
            }
            Text(exercise.title)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
        }
    }

    private var summary: String {
        guard !exercises.isEmpty else { return "Pick at least one move." }
        let minutes = model.timing.minutes(moves: exercises.count, rounds: 1)
        return "\(exercises.count == 1 ? "1 move" : "\(exercises.count) moves"), about \(minutes) min for one round."
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? OwnWorkout.defaultTitle : trimmed
        if let editing {
            editing.title = name
            editing.moves = exercises.map(\.rawValue)
        } else {
            context.insert(OwnWorkout(title: name, exercises: exercises))
        }
        try? context.save()
        dismiss()
    }
}
