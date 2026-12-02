import SwiftData
import SwiftUI

/// New or edit routine: a big name field, the exercises in the order you do them with target sets,
/// "Add exercises" pinned at the bottom, and delete at the end. Saved all at once.
struct RoutineEditorView: View {
    let routine: Routine?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var customExercises: [CustomExercise]
    @State private var draft = RoutineDraft()
    @State private var loaded = false
    @State private var showsPicker = false
    @State private var confirmsDelete = false
    @FocusState private var nameFocused: Bool

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(routine == nil ? "New routine" : "Edit routine")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.muted)
                    TextField("Routine name", text: $draft.name)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .focused($nameFocused)
                        .submitLabel(.done)
                        .onChange(of: draft.name) { _, new in
                            if new.count > TrainingOptions.routineNameLimit { draft.name = String(new.prefix(TrainingOptions.routineNameLimit)) }
                        }
                        .padding(.vertical, Theme.Spacing.xs)
                    TableDivider()
                    if !draft.items.isEmpty {
                        Text("\(Formats.count(draft.items.count, "exercise")), \(Formats.count(draft.setCount, "set"))")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .contentTransition(.numericText())
                    }
                }

                if draft.items.isEmpty {
                    Text("Add the exercises in the order you do them. Three sets each to start.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                } else {
                    TablePanel {
                        ForEach(draft.items.enumerated(), id: \.element.id) { offset, item in
                            if offset > 0 { TableDivider() }
                            EditorEntryRow(
                                number: offset + 1,
                                info: index.info(item.exerciseID),
                                targetSets: item.targetSets,
                                onSetsChange: { sets in setSets(sets, for: item.exerciseID) },
                                onRemove: { remove(item.exerciseID) }
                            )
                            .transition(.opacity)
                        }
                    }
                }

                if routine != nil {
                    Button("Delete routine", role: .destructive) { confirmsDelete = true }
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.danger)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .confirmationDialog("Delete this routine?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                            Button("Delete", role: .destructive, action: delete)
                        } message: {
                            Text("Past workouts logged from it stay in your history.")
                        }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.section)
            .animation(reduceMotion ? nil : Motion.step, value: draft.items)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            SecondaryButton(title: "Add exercises", systemImage: "plus") { showsPicker = true }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save", action: save)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(draft.canSave ? Theme.accent : Theme.muted)
                    .disabled(!draft.canSave)
            }
        }
        .sheet(isPresented: $showsPicker) {
            ExercisePickerView(excluded: Set(draft.items.map(\.exerciseID))) { ids in
                draft.append(ids)
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        if let routine {
            draft = RoutineDraft(routine)
        } else {
            nameFocused = true
        }
    }

    private func setSets(_ sets: Int, for id: String) {
        guard let position = draft.items.firstIndex(where: { $0.exerciseID == id }) else { return }
        draft.items[position].targetSets = sets
    }

    private func remove(_ id: String) {
        draft.items.removeAll { $0.exerciseID == id }
    }

    private func save() {
        guard draft.canSave else { return }
        RoutineActions.save(draft, to: routine, in: context)
        dismiss()
    }

    /// Leaves the editor first, then deletes, so nothing on screen reads a deleted routine.
    private func delete() {
        guard let routine else { return }
        dismiss()
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            RoutineActions.delete(routine, in: context)
        }
    }
}
