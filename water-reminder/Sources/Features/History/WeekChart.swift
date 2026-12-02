import Charts
import SwiftUI

/// Seven bars against a dashed goal line. Days that reached the goal are deep water; the rest are
/// light water; today's label carries the accent.
struct WeekChart: View {
    let week: [DaySummary]
    let topMl: Int
    let unit: VolumeUnit

    private var goalMl: Int { week.last?.goalMl ?? 0 }

    var body: some View {
        Chart {
            ForEach(week) { day in
                BarMark(
                    x: .value("Day", DayKey.date(for: day.day), unit: .day),
                    y: .value("Water", day.totalMl),
                    width: .ratio(Theme.Size.barRatio)
                )
                .foregroundStyle(day.reached ? Theme.accent : Theme.water)
                .clipShape(.rect(cornerRadius: Theme.Radius.bar))
                .accessibilityLabel(DayKey.date(for: day.day).formatted(.dateTime.weekday(.wide)))
                .accessibilityValue("\(Volume.amount(day.totalMl, in: unit)) of \(Volume.amount(day.goalMl, in: unit))")
            }
            RuleMark(y: .value("Goal", goalMl))
                .foregroundStyle(Theme.secondary)
                .lineStyle(StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: Theme.Stroke.goalDash))
                .annotation(position: .top, alignment: .trailing, spacing: Theme.Spacing.xxs) {
                    Text("Goal \(Volume.short(goalMl, in: unit))")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                }
                .accessibilityHidden(true)
        }
        .chartYScale(domain: 0...topMl)
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: week.map { DayKey.date(for: $0.day) }) { value in
                AxisValueLabel(centered: true) {
                    if let date = value.as(Date.self) {
                        let isToday = Calendar.current.isDateInToday(date)
                        Text(date.formatted(.dateTime.weekday(.narrow)))
                            .font(Theme.Typeface.caption.weight(isToday ? .semibold : .regular))
                            .foregroundStyle(isToday ? Theme.accentInk : Theme.secondary)
                    }
                }
            }
        }
        .frame(height: Theme.Size.weekChart)
    }
}
