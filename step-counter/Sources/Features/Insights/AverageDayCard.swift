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
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.lg) {
                figure("Average", value: Int(hourly.reduce(0, +).rounded()).formatted(), unit: "steps", tint: Theme.ink)
                if let peak {
                    figure("Best hour", value: hourLabel(peak), unit: nil, tint: Theme.mint)
                }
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
            if let peak {
                Text("You're most active between \(hourLabel(peak)) and \(hourLabel((peak + 1) % 24)), with \(Int(hourly[peak].rounded()).formatted()) steps on average.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card()
    }

    /// A small caps label over a big number, like the other insight cards.
    private func figure(_ title: String, value: String, unit: String?, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title.uppercased())
                .font(Theme.Typeface.micro)
                .foregroundStyle(tint == Theme.ink ? Theme.muted : tint)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                Text(value)
                    .font(Theme.Typeface.title)
                    .monospacedDigit()
                    .foregroundStyle(tint)
                if let unit {
                    Text(unit)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func hourLabel(_ hour: Int) -> String {
        var components = DateComponents()
        components.hour = hour
        let date = Calendar.current.date(from: components) ?? .now
        return date.formatted(.dateTime.hour())
    }
}
