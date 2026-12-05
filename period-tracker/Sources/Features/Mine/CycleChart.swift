import Charts
import SwiftUI

/// Cycle length per cycle as a line with points, and the average as a dashed rule.
struct CycleChart: View {
    let periods: [PeriodSpan]
    let average: Int

    private var points: [(start: Date, length: Int)] {
        zip(periods, periods.dropFirst()).map { ($0.start, DayKey.days(from: $0.start, to: $1.start)) }
    }

    var body: some View {
        Chart {
            ForEach(points, id: \.start) { point in
                LineMark(x: .value("Cycle start", point.start), y: .value("Days", point.length))
                    .foregroundStyle(Theme.accent)
                    .lineStyle(StrokeStyle(lineWidth: Theme.Stroke.chart, lineCap: .round))
                    .interpolationMethod(.monotone)
                PointMark(x: .value("Cycle start", point.start), y: .value("Days", point.length))
                    .foregroundStyle(Theme.accent)
                    .annotation(position: .top) {
                        Text("\(point.length)")
                            .font(Theme.Typeface.small)
                            .foregroundStyle(Theme.muted)
                    }
            }
            RuleMark(y: .value("Average", average))
                .foregroundStyle(Theme.violet)
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) {
                AxisValueLabel(format: .dateTime.month(.abbreviated))
            }
        }
        .frame(height: Theme.Size.chart)
        // Axis labels live inside a fixed-height plot; past this size they overlap.
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityLabel("Cycle lengths")
        .accessibilityValue(points.map { "\($0.length) days" }.joined(separator: ", "))
    }
}
