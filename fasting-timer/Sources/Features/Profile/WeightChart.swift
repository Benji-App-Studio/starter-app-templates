import Charts
import SwiftUI

/// Weigh-ins over the chosen range, with the goal as a dashed line. With no weigh-ins in the range
/// the chart is empty apart from a short prompt.
struct WeightChart: View {
    let entries: [WeightEntry]
    let goalKg: Double
    let metric: Bool

    var body: some View {
        Chart {
            ForEach(entries) { entry in
                LineMark(x: .value("Date", entry.date), y: .value("Weight", Units.weightValue(entry.kilograms, metric: metric)))
                    .interpolationMethod(.monotone)
                    .foregroundStyle(Theme.accent)
                    .lineStyle(StrokeStyle(lineWidth: Theme.Stroke.chart, lineCap: .round))
                PointMark(x: .value("Date", entry.date), y: .value("Weight", Units.weightValue(entry.kilograms, metric: metric)))
                    .foregroundStyle(Theme.accent)
                    .symbolSize(30)
            }
            if !entries.isEmpty {
                RuleMark(y: .value("Goal", Units.weightValue(goalKg, metric: metric)))
                    .foregroundStyle(Theme.success)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                    .annotation(position: .top, alignment: .leading) {
                        Text("Goal").font(Theme.Typeface.caption).foregroundStyle(Theme.success)
                    }
            }
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
        .frame(height: Theme.Size.chart)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .overlay {
            if entries.isEmpty {
                Text("Log your weight to see your trend.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
        }
        .accessibilityLabel("Weight chart")
    }
}
