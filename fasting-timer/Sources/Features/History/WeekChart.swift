import SwiftUI

/// Hours fasted per day for the last seven days, drawn by hand: days that reached their goal in
/// gold with their hours above, today in dawn blue, other days in neutral steps, and the current
/// plan's goal as a dashed line across. With no fasts the frame and the goal line still show.
struct WeekChart: View {
    let days: [DayHours]
    let goalHours: Int
    let averageHours: Double

    /// Headroom above the tallest bar or the goal line, so neither touches the value labels.
    private static let headroom = 1.08

    private var maxHours: Double { max(Double(goalHours), days.map(\.hours).max() ?? 0) * Self.headroom }
    private var isEmptyWeek: Bool { days.allSatisfy { $0.hours == 0 } }

    private var caption: String {
        isEmptyWeek
            ? "No fasts this week yet, goal \(goalHours)h"
            : "Average \(FastFormat.duration(averageHours * 3600)), goal \(goalHours)h"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text("Last 7 days")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Text(caption)
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)

            ZStack(alignment: .top) {
                GoalLine()
                    .stroke(Theme.muted.opacity(Theme.Tint.goalLine), style: StrokeStyle(lineWidth: Theme.Stroke.goalLine, dash: Theme.Stroke.goalDash))
                    .frame(height: Theme.Stroke.hairline)
                    .offset(y: WeekChartMetrics.valueHeight + Theme.Spacing.xs + WeekChartMetrics.plotHeight * (1 - Double(goalHours) / maxHours))
                HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                    ForEach(days) { day in
                        WeekBar(day: day, maxHours: maxHours)
                    }
                }
            }
            .frame(height: Theme.Size.weekChart)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Last 7 days, \(caption)")
        .accessibilityValue(isEmptyWeek
            ? "No hours fasted"
            : days.map(\.spoken).joined(separator: ", "))
    }
}
