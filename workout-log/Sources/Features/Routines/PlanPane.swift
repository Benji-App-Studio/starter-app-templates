import SwiftData
import SwiftUI

/// My Plan: this week's workouts as a winding path from the bottom up, "Workout 1" at the foot. The
/// next one is the accent card with Kip beside it and START; done ones are ticked; the path is lit
/// up to where you are.
struct PlanPane: View {
    let routines: [Routine]
    let workouts: [Workout]
    let onStart: (Routine) -> Void
    let onNewRoutine: () -> Void

    @Environment(AppModel.self) private var model

    var body: some View {
        let source = planRoutines
        let goal = max(1, model.weeklyGoal)
        let logged = workouts
            .filter { $0.finishedAt != nil && $0.startedAt >= DateMath.startOfWeek(.now) }
            .sorted { $0.startedAt < $1.startedAt }
        let done = logged.count
        let stops = PlanStop.week(routines: source, goal: goal, logged: logged)

        ScrollView {
            if stops.isEmpty {
                EmptyState(
                    mark: .rack,
                    title: "No plan yet",
                    message: "Make a routine and it becomes this week's path, one stop per workout.",
                    actionTitle: "New routine",
                    action: onNewRoutine
                )
                .padding(Theme.Spacing.gutter)
            } else {
                VStack(spacing: 0) {
                    header(done: min(done, goal), goal: goal)
                        .padding(.bottom, Theme.Spacing.lg)
                    ForEach(stops.reversed()) { stop in
                        node(stop)
                        if stop.number > 1 {
                            PlanConnector(from: anchor(stop.number - 1), to: anchor(stop.number))
                                .stroke(stop.state == .upcoming ? Theme.raised : Theme.accent, style: StrokeStyle(lineWidth: Theme.Size.planStroke, lineCap: .round))
                                .frame(height: Theme.Size.planConnector)
                                .accessibilityHidden(true)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
        }
        .defaultScrollAnchor(.bottom)
        .defaultScrollAnchor(.top, for: .alignment)
        .background(Theme.background)
    }

    /// The starter plan's routines, in its order, when they are still saved; otherwise every routine.
    private var planRoutines: [Routine] {
        let planned = model.starterPlan.routines.compactMap { starter in routines.first { $0.name == starter.name } }
        return planned.isEmpty ? routines : planned
    }

    private func anchor(_ number: Int) -> CGFloat {
        number.isMultiple(of: 2) ? Theme.Size.planRightStop : Theme.Size.planLeftStop
    }

    @ViewBuilder private func header(done: Int, goal: Int) -> some View {
        if done >= goal {
            HStack(spacing: Theme.Spacing.sm) {
                Mascot(pose: .cheer, size: Theme.Size.mascotSmall)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Week complete!")
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    Text("All \(goal) done. Extra sessions still count toward your ranks.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Theme.Spacing.md)
            .cardBackground()
        } else {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack {
                    Text("This week")
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Text("\(done) of \(goal) done")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.muted)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
                FillBar(value: Double(done) / Double(goal))
            }
            .padding(Theme.Spacing.md)
            .cardBackground()
            .accessibilityElement(children: .combine)
        }
    }

    private func node(_ stop: PlanStop) -> some View {
        let onLeft = !stop.number.isMultiple(of: 2)
        return HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
            if !onLeft { kipSlot(stop) }
            PlanNodeCard(stop: stop, minutes: stop.routine.minutes(rest: model.restSeconds)) { onStart(stop.routine) }
            if onLeft { kipSlot(stop) }
        }
    }

    /// Kip stands beside the next workout; other rows keep the same gap so the cards zig-zag.
    private func kipSlot(_ stop: PlanStop) -> some View {
        Group {
            if stop.state == .next {
                Mascot(pose: .lift, size: Theme.Size.planInset)
            } else {
                Color.clear
            }
        }
        .frame(width: Theme.Size.planInset)
    }
}
