import Charts
import SwiftUI

/// Minutes per day, Monday to Sunday. Today carries the accent; other days are quiet ink.
struct WeekChart: View {
    let days: [WeekDay]

    var body: some View {
        let top = FocusStats.axisTop(for: days.map(\.minutes))
        Chart(days) { day in
            BarMark(
                x: .value("Day", day.date, unit: .day),
                y: .value("Minutes", day.minutes),
                width: .ratio(Theme.Size.weekBarWidth)
            )
            .foregroundStyle(day.isToday ? Theme.accent : Theme.chartBar)
            .clipShape(.capsule)
            .accessibilityLabel(day.date.formatted(.dateTime.weekday(.wide)))
            .accessibilityValue(TimeFormat.minutes(day.minutes))
        }
        .chartYScale(domain: 0...top)
        .chartYAxis {
            AxisMarks(position: .leading, values: [0, top / 2, top]) { value in
                AxisGridLine()
                    .foregroundStyle(Theme.hairline)
                AxisValueLabel {
                    if let minutes = value.as(Int.self), minutes > 0 {
                        Text(TimeFormat.minutes(minutes))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: days.map(\.date)) { value in
                AxisValueLabel(centered: true) {
                    if let date = value.as(Date.self) {
                        let isToday = days.first { Calendar.current.isDate($0.date, inSameDayAs: date) }?.isToday ?? false
                        Text(date.formatted(.dateTime.weekday(.narrow)))
                            .font(Theme.Typeface.caption.weight(isToday ? .semibold : .regular))
                            .foregroundStyle(isToday ? Theme.accent : Theme.secondary)
                    }
                }
            }
        }
        .frame(height: Theme.Size.weekChart)
        .accessibilityChartDescriptor(WeekChartDescriptor(days: days))
    }
}
