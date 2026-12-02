import Charts
import SwiftUI

/// Cravings per day over the last week. Today in trail green, other days in a quiet neutral.
struct CravingsChart: View {
    let days: [DayCount]
    let peak: Int
    /// One sentence VoiceOver reads for the whole chart.
    let summary: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(peak > 0 ? "Peak \(peak) a day" : "None this week")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            Chart(days) { day in
                BarMark(
                    x: .value("Day", day.day, unit: .day),
                    y: .value("Cravings", Double(day.count)),
                    width: .fixed(Theme.Size.chartBar)
                )
                .foregroundStyle(day.isToday ? Theme.accent : Theme.chartRest)
                .clipShape(.capsule)
                .annotation(position: .top, spacing: Theme.Spacing.xxs) {
                    if day.count > 0 {
                        Text(day.count, format: .number)
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(day.isToday ? Theme.accentInk : Theme.secondary)
                    }
                }
            }
            // Headroom above the tallest bar so its count sits inside the chart, clear of the line above.
            .chartYScale(domain: 0...(Double(max(1, peak)) * Theme.Size.chartHeadroom))
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .chartPlotStyle { plot in
                plot.overlay(alignment: .bottom) {
                    Rectangle().fill(Theme.hairline).frame(height: Theme.Stroke.hairline)
                }
            }
            .frame(height: Theme.Size.chart)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Cravings per day, last \(HistorySummary.chartDays) days")
            .accessibilityValue(summary)
        }
    }
}
