import SwiftData
import SwiftUI

/// The Workout tab: the app header (bell opens reminders), then Tracker or My Plan. Tracker holds the
/// routines and the empty-workout start; My Plan is this week's path. Routines open the editor in
/// this tab's stack; starting goes through the navigator, which asks first if a workout is open.
struct WorkoutTabView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Routine.order), SortDescriptor(\Routine.createdAt)]) private var routines: [Routine]
    @Query(sort: \Workout.startedAt, order: .reverse) private var workouts: [Workout]
    @State private var tab = WorkoutTab.tracker
    @State private var path: [RoutineRoute] = []
    @State private var pending: PendingStart?
    @State private var showsReminders = false

    var body: some View {
        NavigationStack(path: $path) {
            SlidingPanes(tabs: [WorkoutTab.tracker, .plan], selection: tab) { tab in
                switch tab {
                case .tracker:
                    TrackerPane(
                        routines: routines,
                        openWorkout: workouts.first { $0.finishedAt == nil },
                        onResume: { navigator.showsWorkout = true },
                        onStart: start,
                        onNew: { path.append(.new) },
                        onEdit: { path.append(.edit($0)) }
                    )
                case .plan:
                    PlanPane(
                        routines: routines,
                        workouts: workouts,
                        onStart: start,
                        onNewRoutine: { path.append(.new) }
                    )
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                VStack(spacing: Theme.Spacing.sm) {
                    AppHeader { showsReminders = true }
                    PillSegment(items: [(WorkoutTab.tracker, "Tracker"), (WorkoutTab.plan, "My Plan")], selection: $tab)
                        .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
            }
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: RoutineRoute.self) { route in
                switch route {
                case .new: RoutineEditorView(routine: nil)
                case .edit(let routine): RoutineEditorView(routine: routine)
                }
            }
        }
        .task { StarterSeeder.seedIfNeeded(model: model, in: context) }
        .startWorkoutAlert($pending)
        .sheet(isPresented: $showsReminders) { RemindersSheet() }
        .onChange(of: model.dataGeneration) { path.removeAll() }
    }

    private func start(_ routine: Routine?) {
        pending = navigator.begin(routine, in: context)
    }
}
