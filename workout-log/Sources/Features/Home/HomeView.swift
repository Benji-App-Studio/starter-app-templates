import SwiftData
import SwiftUI

/// This week: the week ring hero, the open workout if there is one, and one-tap start for every
/// routine, the one that has waited longest marked "Up next".
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Routine.order), SortDescriptor(\Routine.createdAt)]) private var routines: [Routine]
    @Query(sort: \Workout.startedAt) private var workouts: [Workout]
    @State private var pending: PendingStart?

    private var active: Workout? { workouts.last { $0.finishedAt == nil } }
    private var upNext: Routine? { UpNext.pick(routines) }

    var body: some View {
        let progress = WeekProgress(workouts: workouts, goal: model.weeklyGoal)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    ScreenHeader(title: "This week", subtitle: WeekProgress.rangeLabel())
                    VStack(spacing: Theme.Spacing.md) {
                        WeekRing(days: progress.days, goal: progress.goal, todayIndex: DateMath.weekdayIndex(.now))
                        Text(progress.status(upNext: upNext))
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    if let active {
                        ResumeRow(workout: active) { navigator.showsWorkout = true }
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)

                Section {
                    VStack(spacing: Theme.Spacing.sm) {
                        if routines.isEmpty {
                            EmptyState(
                                mark: .rack,
                                title: "No routines yet",
                                message: "A routine is the list you repeat each session. Build one, or start an empty workout below.",
                                actionTitle: "Build a routine"
                            ) { navigator.tab = .routines }
                                .padding(.vertical, Theme.Spacing.md)
                        } else {
                            TablePanel {
                                ForEach(routines.enumerated(), id: \.element.id) { index, routine in
                                    if index > 0 { TableDivider() }
                                    RoutineStartRow(routine: routine, isNext: routine == upNext && active == nil) {
                                        begin(routine)
                                    }
                                }
                            }
                        }
                        SecondaryButton(title: "Empty workout", systemImage: "plus") { begin(nil) }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: "Start a workout")
                }
            }
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.step, value: active?.id)
        }
        .background(Theme.background)
        .task { StarterSeeder.seedIfNeeded(model: model, in: context) }
        .startWorkoutAlert($pending)
    }

    private func begin(_ routine: Routine?) {
        pending = navigator.begin(routine, in: context)
    }
}
