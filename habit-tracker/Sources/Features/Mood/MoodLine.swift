import Charts
import SwiftUI

/// Moods as a line, one point for each day. It is drawn from the left when it comes on.
struct MoodLine: View {
    /// Oldest first.
    let moods: [MoodEntry]
    let range: MoodChartRange

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDrawn = false

    var body: some View {
        Chart(moods) { entry in
            LineMark(x: .value("Day", entry.date, unit: .day), y: .value("Mood", entry.mood.score))
                .interpolationMethod(.monotone)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .foregroundStyle(Theme.ink)
                .accessibilityHidden(true)
            PointMark(x: .value("Day", entry.date, unit: .day), y: .value("Mood", entry.mood.score))
                .symbolSize(range == .week ? 190 : 70)
                .foregroundStyle(entry.mood.ink.ink)
                .accessibilityLabel(entry.date.formatted(date: .abbreviated, time: .omitted))
                .accessibilityValue(entry.mood.title)
        }
        .chartYScale(domain: -0.08...1.08)
        .chartYAxis {
            AxisMarks(position: .leading, values: [Mood.angry, .calm, .great].map(\.score)) { value in
                AxisGridLine().foregroundStyle(Theme.hairline)
                AxisValueLabel {
                    Text(Mood.allCases.first { $0.score == value.as(Double.self) }?.title ?? "")
                }
            }
        }
        .chartXAxis {
            AxisMarks { _ in AxisValueLabel(format: range == .week ? .dateTime.weekday(.abbreviated) : .dateTime.month().day()) }
        }
        .frame(height: Theme.Size.chart)
        .modifier(InkEdge(shown: isDrawn || reduceMotion ? 1 : 0))
        .animation(.easeInOut(duration: 0.8).delay(0.2), value: isDrawn)
        .card()
        .onAppear { isDrawn = true }
    }
}
