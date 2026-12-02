import Accessibility
import SwiftUI

/// What VoiceOver reads for the week chart: a one-line summary (the total, the busiest day and
/// today), plus the bars as data so Audio Graphs can play the week.
struct WeekChartDescriptor: AXChartDescriptorRepresentable {
    let days: [WeekDay]

    var summary: String {
        let total = days.reduce(0) { $0 + $1.minutes }
        guard total > 0, let busiest = days.max(by: { $0.minutes < $1.minutes }) else {
            return "No focused time yet this week."
        }
        let today = days.first(where: \.isToday)?.minutes ?? 0
        let weekday = busiest.date.formatted(.dateTime.weekday(.wide))
        return "\(TimeFormat.minutes(total)) this week. Busiest day \(weekday), \(TimeFormat.minutes(busiest.minutes)). Today \(TimeFormat.minutes(today))."
    }

    func makeChartDescriptor() -> AXChartDescriptor {
        let top = Double(FocusStats.axisTop(for: days.map(\.minutes)))
        let xAxis = AXCategoricalDataAxisDescriptor(
            title: "Day",
            categoryOrder: days.map { $0.date.formatted(.dateTime.weekday(.wide)) }
        )
        let yAxis = AXNumericDataAxisDescriptor(title: "Focused minutes", range: 0...top, gridlinePositions: []) { value in
            TimeFormat.minutes(Int(value))
        }
        let series = AXDataSeriesDescriptor(
            name: "Focused time",
            isContinuous: false,
            dataPoints: days.map { day in
                AXDataPoint(x: day.date.formatted(.dateTime.weekday(.wide)), y: Double(day.minutes))
            }
        )
        return AXChartDescriptor(
            title: "Focused time this week",
            summary: summary,
            xAxis: xAxis,
            yAxis: yAxis,
            additionalAxes: [],
            series: [series]
        )
    }
}
