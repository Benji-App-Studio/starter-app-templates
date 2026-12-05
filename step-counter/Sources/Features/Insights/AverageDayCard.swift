import Charts
import SwiftUI

/// The shape of a typical day across the period: average steps in each hour.
struct AverageDayCard: View {
    let hourly: [Double]

    private var peak: Int? {
        guard let top = hourly.max(), top > 0 else { return nil }
        return hourly.firstIndex(of: top)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Average day")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            if let peak {
                Text("You move most around \(hourLabel(peak)).")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Chart(Array(hourly.enumerated()), id: \.offset) { hour, value in
                BarMark(x: .value("Hour", hour), y: .value("Steps", value))
                    .foregroundStyle(hour == peak ? Theme.accent : Theme.accent.opacity(0.35))
                    .clipShape(.rect(cornerRadius: Theme.Radius.bar / 2))
            }
            .chartXScale(domain: 0...23)
            .chartXAxis {
                AxisMarks(values: [0, 6, 12, 18]) { value in
                    AxisValueLabel { Text(hourLabel(value.as(Int.self) ?? 0)) }
                }
            }
            .chartYAxis(.hidden)
            .frame(height: Theme.Size.chartCompact)
            .dynamicTypeSize(...Theme.TypeCap.chart)
            .accessibilityLabel("Average steps by hour")
        }
        .card()
    }

    private func hourLabel(_ hour: Int) -> String {
        var components = DateComponents()
        components.hour = hour
        let date = Calendar.current.date(from: components) ?? .now
        return date.formatted(.dateTime.hour())
    }
}
