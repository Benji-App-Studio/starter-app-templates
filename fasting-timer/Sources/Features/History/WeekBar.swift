import SwiftUI

/// One day: its hours above the bar (when it reached the goal, or it is today), the bar, the
/// weekday. A day whose fast reached its own goal is gold; today short of it is dawn blue.
struct WeekBar: View {
    let day: DayHours
    let maxHours: Double

    private var reached: Bool { day.reached }

    private var fill: Color {
        if reached { return Theme.gold }
        if day.isToday { return Theme.accent }
        return day.hours > 0 ? Theme.muted.opacity(Theme.Tint.partialDay) : Theme.track
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(day.hours > 0 && (day.isToday || reached) ? "\(Int(day.hours.rounded()))h" : " ")
                .font(Theme.Typeface.caption)
                .monospacedDigit()
                .foregroundStyle(day.isToday ? Theme.ink : Theme.muted)
                .frame(height: WeekChartMetrics.valueHeight)
            Capsule()
                .fill(fill)
                .frame(
                    width: WeekChartMetrics.barWidth,
                    height: max(WeekChartMetrics.emptyBar, WeekChartMetrics.plotHeight * day.hours / maxHours)
                )
                .frame(height: WeekChartMetrics.plotHeight, alignment: .bottom)
            Text(day.label)
                .font(Theme.Typeface.caption.weight(day.isToday ? .semibold : .regular))
                .foregroundStyle(day.isToday ? Theme.ink : Theme.muted)
                .frame(height: WeekChartMetrics.labelHeight)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity)
    }
}
