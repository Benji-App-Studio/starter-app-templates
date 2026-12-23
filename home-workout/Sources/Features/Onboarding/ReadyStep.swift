import SwiftUI

/// Step 14: the plan, summed up from the answers, then the first few workout days with dates.
struct ReadyStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        StepScroll(title: "Your plan is ready, \(model.displayName)") {
            VStack(spacing: 0) {
                summary
                    .padding(.bottom, Theme.Spacing.section + Theme.Spacing.md + Theme.Spacing.sm)
                    .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.hero))
                Medallion(image: "badge-calendar", size: 76)
                    .padding(.top, -(Theme.Spacing.section + Theme.Spacing.md + 6))
            }
            upcoming
        }
    }

    private var summary: some View {
        let plan = model.goal.plan
        return VStack(spacing: Theme.Spacing.md) {
            Text(model.entitled ? plan.title : "Classic Seven, free every day")
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.onAccent)
                .multilineTextAlignment(.center)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.md) { stats }
                VStack(spacing: Theme.Spacing.sm) { stats }
            }
        }
        .padding(.top, Theme.Spacing.lg)
        .padding(.horizontal, Theme.Spacing.md)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var stats: some View {
        let plan = model.goal.plan
        stat("Goal", model.goal.title)
        divider
        stat("Workouts", model.entitled ? "\(plan.totalSessions(daysPerWeek: model.workoutDays.count))" : "Daily")
        divider
        stat("Days a week", "\(model.workoutDays.count)")
    }

    @ViewBuilder private var divider: some View {
        if !typeSize.isAccessibilitySize {
            Rectangle().fill(Theme.onAccent.opacity(0.35)).frame(width: 1, height: 32)
        }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.onAccentSecondary)
            Text(value)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onAccent)
        }
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .combine)
    }

    /// The next four workout days from today, each with the workout it brings.
    private var upcoming: some View {
        GroupedRows {
            ForEach(Array(nextDays.enumerated()), id: \.offset) { index, date in
                let workout = model.entitled ? model.goal.plan.workout(after: index) : Workout.classic
                let moves = workout.moves(for: model.limitations).count
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: workout.symbol)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                        .background(Theme.accentSoft, in: .circle)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label(for: date))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                        Text(workout.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                    }
                    Spacer(minLength: Theme.Spacing.xs)
                    Text("\(model.timing.minutes(moves: moves, rounds: model.startingRounds)) min")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                }
                .padding(.vertical, Theme.Spacing.sm)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var nextDays: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return (0..<14)
            .compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
            .filter { model.workoutDays.contains(calendar.component(.weekday, from: $0)) }
            .prefix(4)
            .map { $0 }
    }

    private func label(for date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Today" }
        if calendar.isDateInTomorrow(date) { return "Tomorrow" }
        return date.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))
    }
}
