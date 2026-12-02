import SwiftUI

/// Hours fasted per day for the last seven days, drawn by hand: today in dawn blue, other days in
/// neutral steps, the goal as a dashed line across. Days that reached the goal show their hours.
struct WeekChart: View {
    let days: [DayHours]
    let goalHours: Int
    let averageHours: Double

    private var maxHours: Double { max(Double(goalHours), days.map(\.hours).max() ?? 0) * 1.08 }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text("Last 7 days")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Text("Average \(FastFormat.duration(averageHours * 3600)), goal \(goalHours)h")
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)

            ZStack(alignment: .top) {
                GoalLine()
                    .stroke(Theme.muted.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [4, 5]))
                    .frame(height: 1)
                    .offset(y: WeekChartMetrics.valueHeight + Theme.Spacing.xs + WeekChartMetrics.plotHeight * (1 - Double(goalHours) / maxHours))
                HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                    ForEach(days) { day in
                        WeekBar(day: day, goalHours: goalHours, maxHours: maxHours)
                    }
                }
            }
            .frame(height: Theme.Size.weekChart)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Last 7 days")
        .accessibilityValue(days.map { "\($0.label) \(FastFormat.duration($0.hours * 3600))" }.joined(separator: ", "))
    }
}
