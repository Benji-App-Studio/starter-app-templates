import Charts
import SwiftUI

/// Minutes read on each of the last seven days, under the monthly goal.
struct WeekMinutesChart: View {
    let stats: ReadingStats
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    private struct Point: Identifiable {
        let id: Int
        let date: Date
        let minutes: Int
    }

    private var points: [Point] {
        (-6...0).map { offset in
            let date = DayKey.date(daysFromToday: offset)
            let day = DayKey.number(for: date)
            return Point(id: day, date: date, minutes: stats.seconds(on: day) / 60)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionLabel(title: "Last 7 days")
            Chart(points) { point in
                AreaMark(x: .value("Day", point.date, unit: .day), y: .value("Minutes", drawn ? point.minutes : 0))
                    .foregroundStyle(Theme.accentSoft)
                    .interpolationMethod(.monotone)
                LineMark(x: .value("Day", point.date, unit: .day), y: .value("Minutes", drawn ? point.minutes : 0))
                    .foregroundStyle(Theme.accent)
                    .lineStyle(StrokeStyle(lineWidth: Theme.Stroke.chart, lineCap: .round))
                    .interpolationMethod(.monotone)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.day()).foregroundStyle(Theme.muted)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine().foregroundStyle(Theme.hairline)
                    AxisValueLabel().foregroundStyle(Theme.muted)
                }
            }
            .chartYScale(domain: 0...max(points.map(\.minutes).max() ?? 0, 10))
            .frame(height: Theme.Size.chart)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityLabel("Minutes read on each of the last seven days")
        }
        .card(padding: Theme.Spacing.lg)
        .onAppear {
            withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)) { drawn = true }
        }
    }
}
