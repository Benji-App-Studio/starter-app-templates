import Accessibility
import SwiftUI

/// What VoiceOver reads for the week chart: a short summary (the total, the busiest day, today and
/// how many days met the goal), plus the days as data so Audio Graphs can play the week.
struct WeekChartDescriptor: AXChartDescriptorRepresentable {
    let days: [WeekDay]
    /// The daily goal's planned minutes; the axis always reaches it.
    let goalMinutes: Int
    /// Sessions in the daily goal; a day meets the goal with this many sessions.
    let goalSessions: Int

    /// Everything but the week's total, which the figure above the chart already says.
    var detail: String {
        let total = days.reduce(0) { $0 + $1.minutes }
        guard total > 0, let busiest = days.max(by: { $0.minutes < $1.minutes }) else {
            return "No sessions yet this week. Daily goal \(goalSessions) sessions."
        }
        let today = days.first(where: \.isToday)?.minutes ?? 0
        let weekday = busiest.date.formatted(.dateTime.weekday(.wide))
        let met = days.count(where: { goalSessions > 0 && $0.lengths.count >= goalSessions })
        let metText = met == 1 ? "Goal met on 1 day." : "Goal met on \(met) days."
        return "Busiest day \(weekday), \(TimeFormat.minutes(busiest.minutes)). Today \(TimeFormat.minutes(today)). \(metText)"
    }

    var summary: String {
        let total = days.reduce(0) { $0 + $1.minutes }
        return "\(TimeFormat.minutes(total)) this week. \(detail)"
    }

    func makeChartDescriptor() -> AXChartDescriptor {
        let top = Double(FocusStats.axisTop(for: days.map(\.minutes), goal: goalMinutes))
        let xAxis = AXCategoricalDataAxisDescriptor(
            title: "Day",
            categoryOrder: days.map { $0.date.formatted(.dateTime.weekday(.wide)) }
        )
        let yAxis = AXNumericDataAxisDescriptor(title: "Focused minutes", range: 0...top, gridlinePositions: [Double(goalMinutes)]) { value in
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
