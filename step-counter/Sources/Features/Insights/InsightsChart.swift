import Charts
import SwiftUI

/// Bars for the chosen metric, with a dashed average line and, for steps, the goal.
struct InsightsChart: View {
    let bars: [InsightsBar]
    let range: InsightsRange
    let domain: DateInterval
    let metric: MetricKind
    let average: Double
    let goal: Double?

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            chart
            legend
        }
    }

    /// Lines are named under the chart, the way the reference does it, so no label ever sits on a bar.
    private var legend: some View {
        HStack(spacing: Theme.Spacing.lg) {
            if let goal {
                key(Theme.mint, dashed: false, title: "Goal \(metric.format(goal))")
            }
            if average > 0 {
                key(Theme.secondary, dashed: true, title: "Average \(metric.format(average))")
            }
        }
        .font(Theme.Typeface.micro)
        .foregroundStyle(Theme.secondary)
        .monospacedDigit()
        .lineLimit(1)
        .dynamicTypeSize(...Theme.TypeCap.chart)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func key(_ tint: Color, dashed: Bool, title: String) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Path { path in
                path.move(to: CGPoint(x: 0, y: 1))
                path.addLine(to: CGPoint(x: Theme.Size.legendKey, y: 1))
            }
            .stroke(tint, style: StrokeStyle(lineWidth: 2, dash: dashed ? [3, 3] : []))
            .frame(width: Theme.Size.legendKey, height: 2)
            Text(title)
        }
    }

    private var chart: some View {
        Chart {
            ForEach(bars) { bar in
                BarMark(x: .value("Date", bar.start, unit: range.bucket), y: .value(metric.title, bar.value))
                    .foregroundStyle(goal.map { bar.value >= $0 } == true ? Theme.mint : metric.color)
                    .clipShape(.rect(cornerRadius: range == .month ? Theme.Radius.bar / 2 : Theme.Radius.bar))
            }
            if average > 0 {
                RuleMark(y: .value("Average", average))
                    .foregroundStyle(Theme.secondary)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
            if let goal {
                RuleMark(y: .value("Goal", goal))
                    .foregroundStyle(Theme.mint.opacity(0.7))
                    .lineStyle(StrokeStyle(lineWidth: 1.5))
            }
        }
        .chartXScale(domain: domain.start...domain.end)
        .chartXAxis {
            AxisMarks(values: .stride(by: axisStride, count: axisCount)) { _ in
                AxisValueLabel(format: axisFormat)
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing) { _ in
                AxisGridLine().foregroundStyle(Theme.hairline)
                AxisValueLabel()
            }
        }
        .frame(height: Theme.Size.chart)
        .dynamicTypeSize(...Theme.TypeCap.chart)
        .accessibilityLabel("\(metric.title) chart")
        .accessibilityValue("Average \(metric.format(average))")
    }

    private var axisStride: Calendar.Component {
        switch range {
        case .day: .hour
        case .week, .month: .day
        case .year: .month
        }
    }

    private var axisCount: Int {
        switch range {
        case .day: 6
        case .week: 1
        case .month: 7
        case .year: 2
        }
    }

    private var axisFormat: Date.FormatStyle {
        switch range {
        case .day: .dateTime.hour()
        case .week: .dateTime.weekday(.narrow)
        case .month: .dateTime.day()
        case .year: .dateTime.month(.narrow)
        }
    }
}
