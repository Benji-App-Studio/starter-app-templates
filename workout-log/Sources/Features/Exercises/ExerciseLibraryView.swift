import SwiftData
import SwiftUI

/// Every exercise, built-in and your own, with its rank crest: search, the same three orders as the
/// picker, and each row opens the exercise. Pushed inside the caller's navigation stack.
struct ExerciseLibraryView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \CustomExercise.createdAt) private var customExercises: [CustomExercise]
    @Query(filter: #Predicate<Workout> { $0.finishedAt != nil }) private var workouts: [Workout]
    @Query private var weighIns: [BodyWeightEntry]
    @State private var query = ""
    @State private var sort = ExerciseSort.alphabetical

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let ranks = RankMath.exerciseRanks(in: workouts, index: index, bodyweightKg: Bodyweight.current(weighIns, profile: model.profile))
        let needle = query.trimmingCharacters(in: .whitespaces)
        let matching = needle.isEmpty ? index.all : index.all.filter { $0.name.localizedStandardContains(needle) }
        let items = sort.order(matching, ranks: ranks, lastDone: ExerciseSort.lastPerformed(in: workouts))

        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ScreenHeader(title: "Exercises", subtitle: "\(ranks.count) of \(index.all.count) ranked")
                PillSegment(items: ExerciseSort.allCases.map { ($0, $0.title) }, selection: $sort)
                if items.isEmpty {
                    if needle.isEmpty {
                        EmptyState(
                            mark: .plates,
                            title: "Nothing logged yet",
                            message: "Exercises you check off in a workout show up here, the most recent first.",
                            actionTitle: "Show all exercises"
                        ) { sort = .alphabetical }
                    } else {
                        EmptyState(mark: .plates, title: "No “\(needle)” here", message: "Check the spelling, or add it as your own exercise from the picker in a workout.")
                    }
                } else {
                    LazyVStack(spacing: 0) {
                        ForEach(items.enumerated(), id: \.element.id) { offset, exercise in
                            if offset > 0 { TableDivider() }
                            NavigationLink {
                                ExerciseDetailView(exerciseID: exercise.id, initialSegment: ranks[exercise.id] == nil ? .about : .rank)
                            } label: {
                                LibraryRow(exercise: exercise, rank: ranks[exercise.id])
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                    .cardBackground()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
            .animation(reduceMotion ? nil : Motion.step, value: sort)
        }
        .background(Theme.background)
        .searchable(text: $query, prompt: "Search exercises")
        .autocorrectionDisabled()
        .navigationBarTitleDisplayMode(.inline)
    }
}
