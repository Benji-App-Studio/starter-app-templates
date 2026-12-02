import SwiftData
import SwiftUI

/// The exercise library as a picker: search, the 40 built-in exercises and the user's own grouped
/// by muscle under pinned headers, multi-select, and "Create" for a name that is not there yet.
struct ExercisePickerView: View {
    /// Already in the routine: shown as added and not selectable.
    let excluded: Set<String>
    let onAdd: ([String]) -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CustomExercise.createdAt) private var customExercises: [CustomExercise]
    @State private var query = ""
    @State private var selected: [String] = []
    @State private var choosesMuscle = false

    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let sections = index.grouped(matching: query)
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    if trimmedQuery.count > 1, !index.hasExactName(trimmedQuery) {
                        Button { choosesMuscle = true } label: {
                            Label("Create “\(trimmedQuery)”", systemImage: "plus")
                                .font(Theme.Typeface.label)
                                .foregroundStyle(Theme.accent)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, minHeight: Theme.Size.row)
                                .overlay {
                                    RoundedRectangle(cornerRadius: Theme.Radius.table)
                                        .strokeBorder(Theme.accent, style: StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.dash))
                                }
                                .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.md)
                        .confirmationDialog("Which muscle group is “\(trimmedQuery)”?", isPresented: $choosesMuscle, titleVisibility: .visible) {
                            ForEach(MuscleGroup.allCases) { muscle in
                                Button(muscle.rawValue) { create(muscle) }
                            }
                        }
                    }

                    if sections.isEmpty {
                        Text("No exercise matches. Type at least two letters to create it.")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.muted)
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .padding(.top, Theme.Spacing.xl)
                    }

                    ForEach(sections) { section in
                        Section {
                            TablePanel {
                                ForEach(section.exercises.enumerated(), id: \.element.id) { offset, exercise in
                                    if offset > 0 { TableDivider() }
                                    PickerRow(
                                        exercise: exercise,
                                        isSelected: selected.contains(exercise.id),
                                        isAdded: excluded.contains(exercise.id)
                                    ) { toggle(exercise.id) }
                                }
                            }
                            .padding(.horizontal, Theme.Spacing.gutter)
                        } header: {
                            TableSectionHeader(title: section.muscle.rawValue)
                        }
                    }
                }
                .padding(.bottom, Theme.Spacing.xl)
            }
            .background(Theme.background)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search or type a new exercise")
            .autocorrectionDisabled()
            .navigationTitle("Add exercises")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                PrimaryButton(
                    title: selected.isEmpty ? "Pick exercises" : "Add \(Formats.count(selected.count, "exercise"))",
                    isEnabled: !selected.isEmpty,
                    action: confirm
                )
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
        .presentationDragIndicator(.visible)
    }

    private func toggle(_ id: String) {
        if let position = selected.firstIndex(of: id) {
            selected.remove(at: position)
        } else {
            selected.append(id)
        }
    }

    private func create(_ muscle: MuscleGroup) {
        let exercise = CustomExercise(name: trimmedQuery, muscle: muscle)
        context.insert(exercise)
        try? context.save()
        selected.append(exercise.slug)
        query = ""
    }

    private func confirm() {
        onAdd(selected)
        dismiss()
    }
}
