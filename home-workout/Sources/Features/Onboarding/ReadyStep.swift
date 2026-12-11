import SwiftUI

/// Step 14: the plan, summed up from the answers, before the app opens.
struct ReadyStep: View {
    @Environment(AppModel.self) private var model
    @ScaledMetric(relativeTo: .headline) private var iconWidth: CGFloat = 28

    var body: some View {
        let plan = model.goal.plan
        let workout = model.entitled ? plan.workout(after: 0) : Workout.classic
        let moves = workout.moves(for: model.limitations)
        StepScroll {
            PartnerArt(partner: model.partner, pose: "cheer")
                .artHeight(220)
                .frame(maxWidth: .infinity)
            StepTitle(title: "You're all set, \(model.displayName)", subtitle: "Here is what \(model.partner.name) has lined up.")
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                fact("list.bullet.rectangle", model.entitled ? plan.title : "Classic Seven, free every day",
                     model.entitled ? "\(plan.weeks) weeks, \(plan.totalSessions(daysPerWeek: model.workoutDays.count)) workouts" : "Your \(plan.title) unlocks with Pro")
                fact("calendar", "\(model.workoutDays.count) days a week", "Reminders \(model.reminderOn ? "at \(ReminderClock.label(model.reminderMinutes))" : "off")")
                fact("timer", "First up: \(workout.title)",
                     "\(moves.count) moves, about \(model.timing.minutes(moves: moves.count, rounds: model.startingRounds)) minutes")
                if !model.limitations.isEmpty {
                    fact("arrow.triangle.swap", "\(moves.filter { $0.swapReason != nil }.count) moves swapped",
                         "For \(model.limitations.map(\.reason).sorted().joined(separator: " and "))")
                }
            }
            .card()
        }
    }

    private func fact(_ symbol: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
                .frame(width: iconWidth)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Text(detail).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
