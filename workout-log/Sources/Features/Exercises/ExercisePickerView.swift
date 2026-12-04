import SwiftData
import SwiftUI

/// The exercise library as a picker: search, three orders (Alphabetical, By rank, Performed), rows
/// with their rank crest, multi-select, and "Create" for a name that is not there yet. When nothing
/// matches, the empty state names the search and its one action creates it.
struct ExercisePickerView: View {
    /// Already in the routine: shown as added and not selectable.
    let excluded: Set<String>
    let onAdd: ([String]) -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \CustomExercise.createdAt) private var customExercises: [CustomExercise]
    @Query(filter: #Predicate<Workout> { $0.finishedAt != nil }) private var workouts: [Workout]
    @Query private var weighIns: [BodyWeightEntry]
    @State private var query = ""
    @State private var sort = ExerciseSort.alphabetical
    @State private var selected: [String] = []
    @State private var choosesMuscle = false

    private var trimmedQuery: String {
        String(query.trimmingCharacters(in: .whitespaces).prefix(TrainingOptions.exerciseNameLimit))
    }

    private var canCreate: Bool { trimmedQuery.count >= 2 }

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let ranks = RankMath.exerciseRanks(in: workouts, index: index, bodyweightKg: Bodyweight.current(weighIns, profile: model.profile))
        let matching = trimmedQuery.isEmpty ? index.all : index.all.filter { $0.name.localizedStandardContains(trimmedQuery) }
        let items = sort.order(matching, ranks: ranks, lastDone: ExerciseSort.lastPerformed(in: workouts))
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    PillSegment(items: ExerciseSort.allCases.map { ($0, $0.title) }, selection: $sort)

                    if canCreate, !index.hasExactName(trimmedQuery), !items.isEmpty {
                        createButton
                    }

                    if items.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: 0) {
                            ForEach(items.enumerated(), id: \.element.id) { offset, exercise in
                                if offset > 0 { TableDivider() }
                                PickerRow(
                                    exercise: exercise,
                                    rank: ranks[exercise.id],
                                    isSelected: selected.contains(exercise.id),
                                    isAdded: excluded.contains(exercise.id)
                                ) { toggle(exercise.id) }
                            }
                        }
                        .clipShape(.rect(cornerRadius: Theme.Radius.card))
                        .cardBackground()
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xl)
                .animation(reduceMotion ? nil : Motion.step, value: sort)
            }
            .background(Theme.background)
            .confirmationDialog("Which muscle group is “\(trimmedQuery)”?", isPresented: $choosesMuscle, titleVisibility: .visible) {
                ForEach(MuscleGroup.allCases) { muscle in
                    Button(muscle.rawValue) { create(muscle) }
                }
            }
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

    private var createButton: some View {
        Button { choosesMuscle = true } label: {
            Label("Create “\(trimmedQuery)”", systemImage: "plus")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.accent)
                .lineLimit(1)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.row)
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.card)
                        .strokeBorder(Theme.accent, style: StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.dash))
                }
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }

    @ViewBuilder private var emptyState: some View {
        if trimmedQuery.isEmpty, sort == .performed {
            EmptyState(
                mark: .plates,
                title: "Nothing logged yet",
                message: "Exercises you check off in a workout show up here, the most recent first.",
                actionTitle: "Show all exercises"
            ) { sort = .alphabetical }
            .padding(.top, Theme.Spacing.lg)
        } else {
            EmptyState(
                mark: .plates,
                title: "No “\(trimmedQuery)” here",
                message: canCreate
                    ? "Create it as your own exercise and pick its muscle group. It joins the library."
                    : "Type the full name to search, or to create it as your own exercise.",
                actionTitle: canCreate ? "Create “\(trimmedQuery)”" : nil
            ) { choosesMuscle = true }
            .padding(.top, Theme.Spacing.lg)
        }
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
        sort = .alphabetical
    }

    private func confirm() {
        onAdd(selected)
        dismiss()
    }
}
