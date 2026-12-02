import SwiftUI

/// The week as stacked blocks: every finished session is one block, so each day's column is built
/// from the sessions that happened, today's in the accent. A dashed line marks the daily goal at its
/// planned minutes (goal sessions times the focus length). An empty week still draws its seven slots, the baseline
/// and the goal line. One VoiceOver element with a summary, and the days as data for Audio Graphs.
struct WeekBlocks: View {
    let days: [WeekDay]
    /// The daily goal's planned minutes, where the dashed line sits.
    let goalMinutes: Int
    /// Sessions in the daily goal, for what VoiceOver says about it.
    let goalSessions: Int

    private var descriptor: WeekChartDescriptor {
        WeekChartDescriptor(days: days, goalMinutes: goalMinutes, goalSessions: goalSessions)
    }

    var body: some View {
        let top = Double(FocusStats.axisTop(for: days.map(\.minutes), goal: goalMinutes))
        VStack(spacing: Theme.Spacing.xs) {
            Canvas { context, size in
                let slot = size.width / Double(max(days.count, 1))
                let barWidth = slot * Theme.Size.weekBarWidth
                let scale = size.height / top
                for (index, day) in days.enumerated() {
                    let x = slot * Double(index) + (slot - barWidth) / 2
                    var stacked = 0
                    for length in day.lengths {
                        let bottom = size.height - Double(stacked) * scale
                        let height = max(Theme.Size.blockMin, Double(length) * scale - Theme.Size.blockGap)
                        let block = CGRect(x: x, y: bottom - height, width: barWidth, height: height)
                        context.fill(
                            Path(roundedRect: block, cornerRadius: Theme.Radius.block),
                            with: .color(day.isToday ? Theme.accent : Theme.chartBar)
                        )
                        stacked += length
                    }
                }
                var baseline = Path()
                baseline.move(to: CGPoint(x: 0, y: size.height - Theme.Stroke.hairline / 2))
                baseline.addLine(to: CGPoint(x: size.width, y: size.height - Theme.Stroke.hairline / 2))
                context.stroke(baseline, with: .color(Theme.hairline), lineWidth: Theme.Stroke.hairline)

                let goalY = size.height - Double(goalMinutes) * scale
                var goalLine = Path()
                goalLine.move(to: CGPoint(x: 0, y: goalY))
                goalLine.addLine(to: CGPoint(x: size.width, y: goalY))
                context.stroke(
                    goalLine,
                    with: .color(Theme.secondary),
                    style: StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: Theme.Size.goalDash)
                )
            }
            .frame(height: Theme.Size.weekChart)

            HStack(spacing: 0) {
                ForEach(days) { day in
                    Text(day.date.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.caption.weight(day.isToday ? .semibold : .regular))
                        .foregroundStyle(day.isToday ? Theme.accent : Theme.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Focused time this week")
        // The total is read just before, from the figure above, so the value starts after it.
        .accessibilityValue(descriptor.detail)
        .accessibilityChartDescriptor(descriptor)
    }
}
