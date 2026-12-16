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
                StatTile(title: "Current streak", value: "\(stats.currentStreak)", unit: stats.currentStreak == 1 ? "day" : "days", image: "flame", color: .peach)
                StatTile(title: "Best streak", value: "\(stats.bestStreak)", unit: stats.bestStreak == 1 ? "day" : "days", image: "sparkle", color: .butter)
                StatTile(title: "Last 30 days", value: "\(Int((stats.rate30 * 100).rounded()))", unit: "%", symbol: "chart.line.uptrend.xyaxis", color: .sky)
                StatTile(title: "Total done", value: "\(stats.total)", unit: stats.total == 1 ? "time" : "times", symbol: "checkmark.seal.fill", color: .mint)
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
