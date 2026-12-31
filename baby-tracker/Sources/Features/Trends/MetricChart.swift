import Charts
import SwiftUI

/// A bar per day, stacked by part where the metric has parts, against the average. The bars stay and only
/// change height when the range or the entries change.
struct MetricChart: View {
    private struct Bar: Identifiable {
        let day: Date
        let part: String
        let color: Color
        let value: Double
        var id: String { "\(day.timeIntervalSince1970).\(part)" }
    }

    let metric: TrendMetric
    let range: TrendRange
    let average: Double?
    let book: TrendBook
    @Environment(AppModel.self) private var model
    @State private var grown = false

    private var bars: [Bar] {
        range.days(endingAt: book.today).flatMap { day in
            let span = [DayStats.span(of: day)]
            let parts = metric.breakdown(over: span, book: book)
            guard parts.isEmpty else { return parts.map { Bar(day: day, part: $0.title, color: $0.color, value: $0.value) } }
            return [Bar(day: day, part: metric.title, color: metric.seriesColor, value: metric.value(over: span, book: book) ?? 0)]
        }
    }

    var body: some View {
        Chart {
            ForEach(bars) { bar in
                BarMark(x: .value("Day", bar.day, unit: .day), y: .value(metric.title, grown ? bar.value : 0), width: .ratio(0.62))
                    .foregroundStyle(bar.color)
                    .cornerRadius(5)
                    // Today is not over; its bar waits half strong.
                    .opacity(bar.day == book.today && range != .day ? 0.5 : 1)
            }
            if let average, !metric.isPerSession, range != .day {
                RuleMark(y: .value("Average", average))
                    .foregroundStyle(Theme.ink)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [2, 3]))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("Average")
                            .font(Theme.Typeface.micro.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                            .padding(.horizontal, Theme.Spacing.xxs)
                            .background(Theme.surface.opacity(0.8), in: .capsule)
                    }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [3, 3])).foregroundStyle(Theme.hairline)
                AxisValueLabel {
                    if let number = value.as(Double.self) { Text(metric.format(number, unit: model.units.volume)) }
                }
                .foregroundStyle(Theme.secondary)
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: range == .twoWeeks ? 2 : 1)) { _ in
                AxisValueLabel(format: .dateTime.day(), centered: true).foregroundStyle(Theme.secondary)
            }
        }
        .chartLegend(.hidden)
        .frame(height: 280)
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .dynamicTypeSize(...Theme.Typeface.limit)
        .animation(Motion.fill, value: range)
        .onAppear { withAnimation(Motion.fill) { grown = true } }
    }
}
