import SwiftData
import SwiftUI

/// New or edit routine: a big name field, the exercises in the order you do them with target sets,
/// "Add exercises" pinned at the bottom, and delete at the end. Saved all at once. While Save is off a
/// line under the name says why; once anything changed, Back becomes Cancel and asks before the
/// changes go.
struct RoutineEditorView: View {
    let routine: Routine?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var customExercises: [CustomExercise]
    @State private var draft = RoutineDraft()
    @State private var original = RoutineDraft()
    @State private var loaded = false
    @State private var showsPicker = false
    @State private var confirmsDelete = false
    @State private var confirmsCancel = false
    @State private var saveFailed = false
    @FocusState private var nameFocused: Bool
    @FocusState private var setsFocus: String?

    private var hasChanges: Bool { loaded && draft != original }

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
                        .onSubmit { nameFocused = false }
                        .onChange(of: draft.name) { _, new in
                            if new.count > TrainingOptions.routineNameLimit { draft.name = String(new.prefix(TrainingOptions.routineNameLimit)) }
                        }
                        .padding(.vertical, Theme.Spacing.xs)
                    TableDivider()
                    if let missing = draft.missing, hasChanges || routine != nil {
                        Text(missing)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .transition(.opacity)
                    } else if !draft.items.isEmpty {
                        Text("\(Formats.count(draft.items.count, "exercise")), \(Formats.count(draft.setCount, "set"))")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .contentTransition(.numericText())
                    }
                    if saveFailed {
                        Text("The routine was not saved. Try Save again; if it keeps failing, restart the app.")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.danger)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                if draft.items.isEmpty {
                    EmptyState(
                        mark: .rack,
                        title: "No exercises yet",
                        message: "Add them in the order you do them, with Add exercises below. Three sets each to start."
                    )
                } else {
                    VStack(spacing: 0) {
                        ForEach(draft.items.enumerated(), id: \.element.id) { offset, item in
                            if offset > 0 { TableDivider() }
                            EditorEntryRow(
                                number: offset + 1,
                                info: index.info(item.exerciseID),
                                targetSets: item.targetSets,
                                focus: $setsFocus,
                                onSetsChange: { sets in setSets(sets, for: item.exerciseID) },
                                onRemove: { remove(item.exerciseID) }
                            )
                            .transition(.opacity)
                        }
                    }
                    .cardBackground()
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
            .animation(reduceMotion ? nil : Motion.step, value: draft.missing)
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
        .navigationBarBackButtonHidden(hasChanges)
        .toolbar {
            if hasChanges {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { confirmsCancel = true }
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .confirmationDialog("Discard your changes?", isPresented: $confirmsCancel, titleVisibility: .visible) {
                            Button("Discard changes", role: .destructive) { dismiss() }
                            Button("Keep editing", role: .cancel) {}
                        } message: {
                            Text(routine == nil ? "This routine has not been saved." : "The routine keeps its last saved version.")
                        }
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(draft.canSave ? Theme.accent : Theme.muted)
                    .disabled(!draft.canSave)
            }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Next", action: nextSetsField)
                    .disabled(nextField(after: setsFocus) == nil)
                Button("Done", action: closeKeyboard)
                    .bold()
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
        if let routine {
            draft = RoutineDraft(routine)
        } else {
            nameFocused = true
        }
        original = draft
        loaded = true
    }

    private func nextField(after id: String?) -> String? {
        guard let id, let position = draft.items.firstIndex(where: { $0.exerciseID == id }),
              position + 1 < draft.items.count else { return nil }
        return draft.items[position + 1].exerciseID
    }

    private func closeKeyboard() {
        setsFocus = nil
        nameFocused = false
    }

    private func nextSetsField() {
        setsFocus = nextField(after: setsFocus)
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
        guard RoutineActions.save(draft, to: routine, in: context) else {
            saveFailed = true
            return
        }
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
