import SwiftData
import SwiftUI

/// Workouts and records, switched by the segment bar. Sessions open the saved workout; records
/// open the exercise's history.
struct HistoryView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query(filter: #Predicate<Workout> { $0.finishedAt != nil }, sort: \Workout.startedAt, order: .reverse)
    private var workouts: [Workout]
    @Query(sort: [SortDescriptor(\Routine.order), SortDescriptor(\Routine.createdAt)]) private var routines: [Routine]
    @Query private var customExercises: [CustomExercise]
    @State private var segment = HistorySegment.workouts
    @State private var path = NavigationPath()

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let records = RecordMath.records(in: workouts)
        NavigationStack(path: $path) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                        ScreenHeader(title: "History", subtitle: subtitle, masthead: true)
                        HistorySegmentBar(segment: $segment, workoutCount: workouts.count, recordCount: records.count)
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xl)

                    switch segment {
                    case .workouts:
                        WorkoutsPane(workouts: workouts, units: model.units) { navigator.tab = .home }
                    case .records:
                        RecordsPane(
                            records: records,
                            trends: records.isEmpty ? [:] : RecordMath.topSetTrends(in: workouts, limit: Theme.Size.sparkSessions),
                            planned: records.isEmpty ? plannedExercises(index) : [],
                            index: index,
                            units: model.units
                        ) { navigator.tab = .home }
                    }
                }
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollEdgeEffectStyle(.hard, for: .top)
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Workout.self) { workout in
                WorkoutDetailView(workout: workout)
            }
            .navigationDestination(for: ExerciseRoute.self) { route in
                ExerciseDetailView(exerciseID: route.exerciseID)
            }
            .sensoryFeedback(.selection, trigger: segment)
        }
        .onChange(of: model.dataGeneration) { path = NavigationPath() }
    }

    private var subtitle: String {
        workouts.isEmpty ? "Nothing logged yet" : Formats.count(workouts.count, "workout")
    }

    /// Every exercise in the routines once, in routine order.
    private func plannedExercises(_ index: ExerciseIndex) -> [ExerciseInfo] {
        var seen = Set<String>()
        return routines.flatMap(\.orderedEntries).compactMap { entry in
            seen.insert(entry.exerciseID).inserted ? index.info(entry.exerciseID) : nil
        }
    }
}
