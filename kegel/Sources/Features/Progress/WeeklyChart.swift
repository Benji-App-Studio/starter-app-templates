import Charts
import SwiftUI

/// Minutes trained on each of the last seven days.
struct WeeklyChart: View {
    let days: [(day: Date, minutes: Double)]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Last 7 days")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Chart(days, id: \.day) { item in
                BarMark(x: .value("Day", item.day, unit: .day),
                        y: .value("Minutes", item.minutes))
                    .foregroundStyle(Calendar.current.isDateInToday(item.day) ? Theme.accent : Theme.steel)
                    .clipShape(.rect(cornerRadius: Theme.Radius.small / 2))
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                        .foregroundStyle(Theme.muted)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine().foregroundStyle(Theme.hairline)
                    AxisValueLabel().foregroundStyle(Theme.muted)
                }
            }
            .frame(height: Theme.Size.chart)
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Minutes trained in the last 7 days")
        .accessibilityValue(days.map { "\($0.day.formatted(.dateTime.weekday(.wide))) \(Int($0.minutes.rounded())) minutes" }.joined(separator: ", "))
    }
}
