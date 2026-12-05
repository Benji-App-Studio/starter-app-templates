import Charts
import SwiftUI

/// Minutes read over the span: a bar a day for a week or a month, a bar a month beyond that. The
/// bars grow from the baseline once when the chart first appears.
struct MinutesChart: View {
    let range: StatsRange
    let interval: DateInterval
    let sessions: [ReadingSession]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    private struct Bar: Identifiable {
        let id: Date
        let minutes: Int
    }

    private var byMonth: Bool { range == .year || range == .all }

    private var bars: [Bar] {
        let calendar = Calendar.current
        var sums: [Date: Int] = [:]
        for session in sessions {
            let key = byMonth
                ? calendar.dateInterval(of: .month, for: session.date)?.start ?? session.date
                : calendar.startOfDay(for: session.date)
            sums[key, default: 0] += session.seconds
        }
        var result: [Bar] = []
        var cursor = byMonth ? calendar.dateInterval(of: .month, for: interval.start)?.start ?? interval.start : interval.start
        while cursor < interval.end {
            result.append(Bar(id: cursor, minutes: (sums[cursor] ?? 0) / 60))
            cursor = calendar.date(byAdding: byMonth ? .month : .day, value: 1, to: cursor) ?? interval.end
        }
        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionLabel(title: byMonth ? "Minutes read by month" : "Minutes read by day")
            Chart(bars) { bar in
                BarMark(
                    x: .value(byMonth ? "Month" : "Day", bar.id, unit: byMonth ? .month : .day),
                    y: .value("Minutes", drawn ? bar.minutes : 0)
                )
                .foregroundStyle(Theme.accent)
                .clipShape(.rect(cornerRadius: Theme.Radius.small / 2))
            }
            .chartXAxis {
                if byMonth {
                    AxisMarks(values: .stride(by: .month, count: max(bars.count / 6, 1))) { _ in
                        AxisValueLabel(format: .dateTime.month(.narrow)).foregroundStyle(Theme.muted)
                    }
                } else {
                    AxisMarks(values: .stride(by: .day, count: range == .week ? 1 : 5)) { _ in
                        AxisValueLabel(format: range == .week ? .dateTime.weekday(.narrow) : .dateTime.day()).foregroundStyle(Theme.muted)
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine().foregroundStyle(Theme.hairline)
                    AxisValueLabel().foregroundStyle(Theme.muted)
                }
            }
            .chartYScale(domain: 0...max(bars.map(\.minutes).max() ?? 0, 10))
            .frame(height: Theme.Size.chart)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityLabel("Minutes read, \(range.title.lowercased())")
            .accessibilityValue("\(bars.reduce(0) { $0 + $1.minutes }) minutes in total")
        }
        .card()
        .onAppear {
            withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)) { drawn = true }
        }
    }
}
