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
                    .annotation(position: .top, alignment: .leading) {
                        Text("avg \(metric.format(average))")
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.secondary)
                    }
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
