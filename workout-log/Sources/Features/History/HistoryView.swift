import SwiftData
import SwiftUI

/// Workouts and records, switched by the pill segment. Sessions open the saved workout; records
/// open the exercise. Pushed inside the caller's navigation stack (Profile links to it).
struct HistoryView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query(filter: #Predicate<Workout> { $0.finishedAt != nil }, sort: \Workout.startedAt, order: .reverse)
    private var workouts: [Workout]
    @Query(sort: [SortDescriptor(\Routine.order), SortDescriptor(\Routine.createdAt)]) private var routines: [Routine]
    @Query private var customExercises: [CustomExercise]
    @State private var segment = HistorySegment.workouts

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let records = RecordMath.records(in: workouts)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    ScreenHeader(title: "History", subtitle: subtitle)
                    PillSegment(
                        items: [
                            (HistorySegment.workouts, "Workouts \(workouts.count)"),
                            (HistorySegment.records, "Best lifts \(records.count)")
                        ],
                        selection: $segment
                    )
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)

                switch segment {
                case .workouts:
                    WorkoutsPane(workouts: workouts, units: model.units, onStart: startTraining)
                case .records:
                    RecordsPane(
                        records: records,
                        trends: records.isEmpty ? [:] : RecordMath.topSetTrends(in: workouts, limit: Theme.Size.sparkSessions),
                        planned: records.isEmpty ? plannedExercises(index) : [],
                        index: index,
                        units: model.units,
                        onStart: startTraining
                    )
                }
            }
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Nothing logged yet: off to the Workout tab, where routines start.
    private func startTraining() {
        navigator.tab = .workout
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
