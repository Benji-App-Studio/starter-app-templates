import SwiftUI

/// The hero of History: minutes focused this week in Unbounded over the week's session blocks, the
/// daily goal dashed across them and named in a legend under the days.
struct WeekSummary: View {
    let stats: FocusStats
    let today: Date
    /// The daily goal's planned minutes (goal sessions times the focus length), for the dashed line.
    let goalMinutes: Int
    /// Sessions in the daily goal.
    let goalSessions: Int

    var body: some View {
        let calendar = Calendar.current
        let days = stats.weekDays(containing: today).map { date in
            let total = stats.total(on: date)
            return WeekDay(date: date, minutes: total.minutes, lengths: total.lengths, isToday: calendar.isDate(date, inSameDayAs: today))
        }
        let week = stats.weekMinutes(containing: today)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Focused this week")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                Text(TimeFormat.minutes(week))
                    .font(Theme.Typeface.numeralLarge)
                    .tracking(Theme.Typeface.numeralTracking)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Typeface.figureFit)
                    .numericTransition(Double(week))
            }
            .accessibilityElement(children: .combine)

            WeekBlocks(days: days, goalMinutes: goalMinutes, goalSessions: goalSessions)

            HStack(spacing: Theme.Spacing.xs) {
                GoalLegendMark()
                Text("Daily goal, \(goalSessions) × \(TimeFormat.minutes(goalMinutes / max(goalSessions, 1)))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
            .accessibilityHidden(true)
        }
    }
}
