import SwiftUI

/// Completion per week as rounded bars on a quiet grid: the current week in the accent, the others
/// quieter, weeks with nothing due as a flat track.
struct WeeklyBars: View {
    let weeks: [WeekRate]

    private static let plotHeight = Theme.Size.chartHeight
    private static let minBar = Theme.Size.chartMinBar
    private static let axisWidth = Theme.Size.chartAxis

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                AxisLabels(plotHeight: Self.plotHeight, width: Self.axisWidth)
                    .frame(width: Self.axisWidth, height: Self.plotHeight)
                HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                    ForEach(weeks.enumerated(), id: \.element.id) { index, week in
                        RoundedRectangle(cornerRadius: Theme.Radius.bar)
                            .fill(color(for: week, isCurrent: index == weeks.count - 1))
                            .frame(maxWidth: .infinity)
                            .frame(height: max(Self.minBar, (week.rate ?? 0) * Self.plotHeight))
                    }
                }
                .frame(height: Self.plotHeight, alignment: .bottom)
                .background(alignment: .bottom) {
                    GridLines(plotHeight: Self.plotHeight)
                }
            }
            HStack(spacing: Theme.Spacing.xs) {
                Color.clear.frame(width: Self.axisWidth, height: Theme.Line.hairline)
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(weeks.enumerated(), id: \.element.id) { index, week in
                        let isCurrent = index == weeks.count - 1
                        Text(isCurrent ? "Now" : week.start.formatted(.dateTime.month(.abbreviated).day()))
                            .font(isCurrent ? Theme.Typeface.axisStrong : Theme.Typeface.axis)
                            .foregroundStyle(isCurrent ? Theme.ink : Theme.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Completion by week")
        .accessibilityValue(summary)
    }

    private func color(for week: WeekRate, isCurrent: Bool) -> Color {
        guard week.rate != nil else { return Theme.track }
        return isCurrent ? Theme.accent : Theme.accentQuiet
    }

    private var summary: String {
        weeks.map { week in
            let label = week.start.formatted(.dateTime.month(.wide).day())
            let value = week.rate.map { $0.formatted(.percent.precision(.fractionLength(0))) } ?? "nothing due"
            return "Week of \(label), \(value)"
        }
        .joined(separator: ". ")
    }
}
