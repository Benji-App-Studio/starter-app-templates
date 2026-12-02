import SwiftUI

/// Everything on Progress once there is at least one habit.
struct ProgressContent: View {
    let habits: [Habit]
    let weeks: Int
    let onOpen: (Habit) -> Void

    var body: some View {
        let today = Date.now
        let records = habits.map(\.record)
        let stats = records.map { StreakMath.stats(for: $0, today: today) }
        let perfectDays = StreakMath.perfectDayStreak(records, today: today)

        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            HeroNumber(
                value: perfectDays,
                label: perfectDays == 1 ? "perfect day in a row" : "perfect days in a row",
                caption: perfectDays > 0
                    ? "Every habit done, every day it was due."
                    : "Finish everything due today to start one."
            )

            CardSection(title: "Completion by week") {
                WeeklyBars(weeks: StreakMath.weeklyRates(records, today: today, weeks: weeks))
            }

            HStack(spacing: Theme.Spacing.sm) {
                StatTile(
                    value: StreakMath.overallRate30(records, today: today).formatted(.percent.precision(.fractionLength(0))),
                    label: "last 30 days"
                )
                StatTile(value: stats.reduce(0) { $0 + $1.total }.formatted(), label: "check-ins")
                StatTile(value: (stats.map(\.bestStreak).max() ?? 0).formatted(), label: "best streak")
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Habits")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(zip(habits, stats)), id: \.0.id) { habit, stat in
                    HabitProgressRow(habit: habit, stats: stat, today: today) { onOpen(habit) }
                }
            }
        }
    }
}
