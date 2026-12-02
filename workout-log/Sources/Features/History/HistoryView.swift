import SwiftData
import SwiftUI

/// Workouts and records, switched by a segmented control. Sessions open the saved workout; records
/// open the exercise's history.
struct HistoryView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query(filter: #Predicate<Workout> { $0.finishedAt != nil }, sort: \Workout.startedAt, order: .reverse)
    private var workouts: [Workout]
    @Query private var customExercises: [CustomExercise]
    @State private var segment = HistorySegment.workouts
    @State private var path = NavigationPath()

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        NavigationStack(path: $path) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                        ScreenHeader(title: "History", subtitle: subtitle)
                        Picker("Show", selection: $segment) {
                            ForEach(HistorySegment.allCases) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xl)

                    switch segment {
                    case .workouts:
                        WorkoutsPane(workouts: workouts, units: model.units) { navigator.tab = .home }
                    case .records:
                        RecordsPane(records: RecordMath.records(in: workouts), index: index, units: model.units) { navigator.tab = .home }
                    }
                }
                .padding(.bottom, Theme.Spacing.section)
            }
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

    private var subtitle: String? {
        workouts.isEmpty ? nil : Formats.count(workouts.count, "workout")
    }
}
