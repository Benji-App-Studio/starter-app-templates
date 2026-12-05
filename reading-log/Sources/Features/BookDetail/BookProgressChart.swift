import Charts
import SwiftUI

/// The last 7 or 14 days of one book: pages or minutes a day, as a line with a dot on each day
/// that had reading.
struct BookProgressChart: View {
    let sessions: [ReadingSession]
    @State private var days = 7
    @State private var showsTime = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Point: Identifiable {
        let id: Int
        let date: Date
        let value: Int
    }

    private var points: [Point] {
        let stats = ReadingStats(sessions: sessions)
        return (0..<days).map { index in
            let offset = index - (days - 1)
            let date = DayKey.date(daysFromToday: offset)
            let day = DayKey.number(for: date)
            return Point(id: day, date: date, value: showsTime ? stats.seconds(on: day) / 60 : stats.pages(on: day))
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.xs) {
                Chip(title: "7 DAYS", isSelected: days == 7) { days = 7 }
                Chip(title: "14 DAYS", isSelected: days == 14) { days = 14 }
                Spacer(minLength: 0)
            }
            HStack(spacing: Theme.Spacing.xs) {
                Chip(title: "PAGES READ", isSelected: !showsTime) { showsTime = false }
                Chip(title: "READ TIME", isSelected: showsTime) { showsTime = true }
                Spacer(minLength: 0)
            }
            Chart(points) { point in
                LineMark(x: .value("Day", point.date, unit: .day), y: .value(showsTime ? "Minutes" : "Pages", point.value))
                    .foregroundStyle(Theme.accent)
                    .lineStyle(StrokeStyle(lineWidth: Theme.Stroke.chart, lineCap: .round))
                    .interpolationMethod(.monotone)
                if point.value > 0 {
                    PointMark(x: .value("Day", point.date, unit: .day), y: .value(showsTime ? "Minutes" : "Pages", point.value))
                        .foregroundStyle(Theme.accent)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: days == 7 ? 1 : 2)) { _ in
                    AxisValueLabel(format: .dateTime.day()).foregroundStyle(Theme.muted)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine().foregroundStyle(Theme.hairline)
                    AxisValueLabel().foregroundStyle(Theme.muted)
                }
            }
            .chartYScale(domain: 0...max(points.map(\.value).max() ?? 0, 10))
            .frame(height: Theme.Size.chart)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: days)
            .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: showsTime)
            .accessibilityLabel("\(showsTime ? "Minutes" : "Pages") read a day over the last \(days) days")
            if points.allSatisfy({ $0.value == 0 }) {
                Text("No reading in the last \(days) days.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .card()
        .sensoryFeedback(.selection, trigger: days)
        .sensoryFeedback(.selection, trigger: showsTime)
    }
}
