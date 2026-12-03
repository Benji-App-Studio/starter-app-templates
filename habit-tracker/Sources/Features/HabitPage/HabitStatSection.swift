import SwiftUI

/// A habit's numbers: the month calendar, four tiles and the year of dots. Shared by the habit page
/// and the Stats tab.
struct HabitStatSection: View {
    let habit: Habit

    var body: some View {
        let record = habit.record
        let stats = StreakMath.stats(for: record, today: .now)
        VStack(spacing: Theme.Spacing.md) {
            MonthCalendar(color: habit.color) { date in
                StreakMath.isDone(record, on: date) ? 1 : (StreakMath.isScheduled(record, on: date) ? 0 : nil)
            }
            .card()
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
                StatTile(title: "Current streak", value: "\(stats.currentStreak)d", image: "flame")
                StatTile(title: "Best streak", value: "\(stats.bestStreak)d", image: "sparkle")
                StatTile(title: "Last 30 days", value: stats.rate30.formatted(.percent.precision(.fractionLength(0))), symbol: "chart.line.uptrend.xyaxis")
                StatTile(title: "Total done", value: "\(stats.total)", symbol: "checkmark.seal.fill")
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("This year")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                YearGrid(color: habit.color) { StreakMath.isDone(record, on: $0) }
            }
            .card()
        }
    }
}
