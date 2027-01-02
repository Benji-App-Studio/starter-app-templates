import Charts
import SwiftUI

/// Weight and temperature as lines, when there is something to draw.
struct BodyCard: View {
    let diary: Diary
    let metric: Bool

    private struct Point: Identifiable { let day: Day, stored: Double, value: Double; var id: Int { day.number } }

    var body: some View {
        let weight = points(\.weightKg) { Units.weightValue($0, metric: metric) }, temperature = points(\.temperatureC) { Units.temperatureValue($0, metric: metric) }
        if weight.count > 1 { card("Weight", weight, Theme.leaf) { Units.weight($0, metric: metric) } }
        if temperature.count > 1 { card("Temperature", temperature, Theme.accentInk) { Units.temperature($0, metric: metric) } }
    }

    private func points(_ path: KeyPath<DayLog, Double?>, _ shown: (Double) -> Double) -> [Point] {
        diary.logs.compactMap { day, log in log[keyPath: path].map { Point(day: day, stored: $0, value: shown($0)) } }.filter { $0.day > diary.today - 120 && $0.day <= diary.today }.sorted { $0.day < $1.day }
    }

    private func card(_ title: String, _ points: [Point], _ color: Color, text: (Double) -> String) -> some View {
        let last = points.last.map { text($0.stored) } ?? "", values = points.map(\.value), low = values.min() ?? 0, high = values.max() ?? 1, room = max(0.4, (high - low) * 0.3)
        return Card(spacing: Theme.Spacing.sm) {
            CardTitle(title)
            Chart(points) { point in
                LineMark(x: .value("Day", point.day.stamp), y: .value(title, point.value)).interpolationMethod(.monotone).foregroundStyle(color).lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                PointMark(x: .value("Day", point.day.stamp), y: .value(title, point.value)).foregroundStyle(color).symbolSize(26)
            }
            .chartYScale(domain: (low - room)...(high + room))
            .chartYAxis { AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { AxisGridLine().foregroundStyle(Theme.line); AxisValueLabel().foregroundStyle(Theme.secondary) } }
            .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) { AxisValueLabel(format: .dateTime.month(.abbreviated).day()).foregroundStyle(Theme.secondary) } }
            .frame(height: 130)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityLabel("\(title), last \(last)")
            Text("Last: \(last)").font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
        }
    }
}
