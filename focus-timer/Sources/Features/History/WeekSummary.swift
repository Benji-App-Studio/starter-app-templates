import Charts
import SwiftUI

/// The hero of History: minutes focused this week in Unbounded over a chart of each day.
struct WeekSummary: View {
    let stats: FocusStats
    let today: Date
    /// Offered over the empty chart when nothing is saved yet this week.
    let onSetDial: () -> Void

    var body: some View {
        let calendar = Calendar.current
        let days = stats.weekDays(containing: today).map { date in
            WeekDay(date: date, minutes: stats.total(on: date).minutes, isToday: calendar.isDate(date, inSameDayAs: today))
        }
        let week = days.reduce(0) { $0 + $1.minutes }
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
            if week == 0 {
                // A new week takes the chart's place rather than drawing empty bars, and grows with the text.
                EmptyWeekNote(onSetDial: onSetDial)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.weekChart)
            } else {
                WeekChart(days: days)
            }
        }
    }
}
