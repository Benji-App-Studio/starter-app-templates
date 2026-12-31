import Charts
import SwiftUI

/// The top weight of each session as a chalk line on the gym-floor grid. The latest point is the
/// one in amber; the rest of the chart stays quiet.
struct TopSetChart: View {
    let sessions: [ExerciseSession]
    let units: WeightUnit

    private struct Point: Identifiable {
        let id: Int
        let date: Date
        let value: Double
    }

    private var points: [Point] {
        sessions.enumerated().map { offset, session in
            Point(id: offset, date: session.startedAt, value: units.display(session.topWeightKg))
        }
    }

    var body: some View {
        let points = points
        Chart(points) { point in
            LineMark(x: .value("Session", point.id), y: .value("Top set", point.value))
                .interpolationMethod(.monotone)
                .foregroundStyle(Theme.ink)
                .lineStyle(StrokeStyle(lineWidth: Theme.Line.chart, lineCap: .round))
            PointMark(x: .value("Session", point.id), y: .value("Top set", point.value))
                .foregroundStyle(point.id == points.count - 1 ? Theme.accent : Theme.ink)
                .symbolSize(point.id == points.count - 1 ? Theme.Size.chartPointLatest : Theme.Size.chartPoint)
        }
        .chartPlotStyle { $0.plotSweep() }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis {
            AxisMarks(values: [0, max(0, points.count - 1)]) { value in
                // The last date hangs inside the plot, or the edge would drop it.
                AxisValueLabel(anchor: value.index == 0 ? .topLeading : .topTrailing) {
                    if let index = value.as(Int.self), points.indices.contains(index) {
                        Text(Formats.shortDate(points[index].date))
                            .font(Theme.Typeface.axis)
                            .foregroundStyle(Theme.muted)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.dash))
                    .foregroundStyle(Theme.hairline)
                AxisValueLabel {
                    if let number = value.as(Double.self) {
                        Text(number.formatted(.number.precision(.fractionLength(0)).grouping(.never)))
                            .font(Theme.Typeface.axis)
                            .foregroundStyle(Theme.muted)
                    }
                }
            }
        }
        .frame(height: Theme.Size.chart)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Top set per session")
        .accessibilityValue(summary)
    }

    private var summary: String {
        guard let first = points.first, let last = points.last else { return "" }
        let firstText = first.value.formatted(.number.precision(.fractionLength(0...1)))
        let lastText = last.value.formatted(.number.precision(.fractionLength(0...1)))
        return "From \(firstText) to \(lastText) \(units.rawValue) over \(points.count) sessions"
    }
}
