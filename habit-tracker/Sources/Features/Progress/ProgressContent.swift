import SwiftUI

/// Everything on Progress. With no habits the screen keeps its shape: the perfect-days number at
/// zero, the board with its days and empty rows, the week chart's frame, and one socket that adds
/// the first habit.
struct ProgressContent: View {
    let habits: [Habit]
    let weeks: Int
    let onOpen: (Habit) -> Void
    let onAdd: () -> Void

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

            HabitPegboard(habits: habits, records: records, today: today)

            CardSection(title: "Completion by week") {
                WeeklyBars(weeks: StreakMath.weeklyRates(records, today: today, weeks: weeks))
            }

            if habits.isEmpty {
                AddSocket(
                    title: "Add your first habit",
                    detail: "Check it off on Today and the board starts to fill",
                    action: onAdd
                )
            } else {
                StatRow {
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
                        HabitProgressRow(habit: habit, stats: stat) { onOpen(habit) }
                    }
                }
            }
        }
    }
}
