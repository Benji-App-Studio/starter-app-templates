import SwiftData
import SwiftUI

/// This week: the week ring hero, the week as a set table (sessions done, then the ones still to do
/// up to the goal, each with the routine the rotation puts there and a start), the week board
/// against last week, and one-tap start for every other routine.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Routine.order), SortDescriptor(\Routine.createdAt)]) private var routines: [Routine]
    @Query(sort: \Workout.startedAt) private var workouts: [Workout]
    @State private var pending: PendingStart?

    private var active: Workout? { workouts.last { $0.finishedAt == nil } }

    var body: some View {
        let progress = WeekProgress(workouts: workouts, goal: model.weeklyGoal)
        let plan = WeekPlan(workouts: workouts, routines: routines, goal: model.weeklyGoal)
        let others = routines.filter { !plan.plannedRoutineIDs.contains($0.persistentModelID) }
        let weekDone = plan.daysTrained >= plan.goal
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    ScreenHeader(title: "This week", subtitle: WeekProgress.rangeLabel(), masthead: true)
                    VStack(spacing: Theme.Spacing.md) {
                        WeekRing(days: progress.days, goal: progress.goal, todayIndex: DateMath.weekdayIndex(.now))
                        Text(progress.status(upNext: UpNext.pick(routines)))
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
                    TablePanel {
                        ForEach(plan.slots.enumerated(), id: \.element.id) { offset, slot in
                            if offset > 0 { TableDivider() }
                            WeekSlotRow(slot: slot, units: model.units, highlightsNext: active == nil, onStart: begin)
                        }
                    }
                    .clipShape(.rect(cornerRadius: Theme.Radius.table))
                    .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: "Sessions")
                }

                Section {
                    WeekBoard(plan: plan, units: model.units)
                        .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: "Against last week")
                }

                Section {
                    VStack(spacing: Theme.Spacing.sm) {
                        if routines.isEmpty {
                            AddRow(title: "Build a routine", detail: "Name it, pick exercises and sets, and it fills the week") {
                                navigator.tab = .routines
                            }
                        } else if !others.isEmpty {
                            TablePanel {
                                ForEach(others.enumerated(), id: \.element.id) { offset, routine in
                                    if offset > 0 { TableDivider() }
                                    RoutineStartRow(routine: routine, isNext: weekDone && active == nil && routine == UpNext.pick(routines)) {
                                        begin(routine)
                                    }
                                }
                            }
                        }
                        SecondaryButton(title: "Empty workout", systemImage: "plus") { begin(nil) }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: Self.startTitle(hasRoutines: !routines.isEmpty, hasOthers: !others.isEmpty, weekDone: weekDone))
                }
            }
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.step, value: active?.id)
        }
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.background)
        .task { StarterSeeder.seedIfNeeded(model: model, in: context) }
        .startWorkoutAlert($pending)
    }

    private static func startTitle(hasRoutines: Bool, hasOthers: Bool, weekDone: Bool) -> String {
        if !hasRoutines { return "Routines" }
        if weekDone { return "Bonus session" }
        return hasOthers ? "Other routines" : "Off the plan"
    }

    private func begin(_ routine: Routine?) {
        pending = navigator.begin(routine, in: context)
    }
}
