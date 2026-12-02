import Charts
import SwiftUI

/// Minutes listened per night for the last week. Tonight carries the accent; the other nights sit
/// in a quiet step of it, so the one bar that matters reads first.
struct NightsChart: View {
    let bars: [NightBar]

    /// The axis tops out on a clean half hour.
    private var top: Int {
        let peak = max(30, bars.map(\.minutes).max() ?? 0)
        return Int((Double(peak) / 30).rounded(.up)) * 30
    }

    var body: some View {
        Chart(bars) { bar in
            BarMark(
                x: .value("Night", bar.night.formatted(.dateTime.weekday(.abbreviated))),
                y: .value("Minutes", bar.minutes),
                width: .ratio(0.5)
            )
            .foregroundStyle(bar.isTonight ? Theme.accent : Theme.accent.opacity(Theme.Tint.restingBar))
            .accessibilityLabel(bar.isTonight ? "Tonight" : bar.night.formatted(.dateTime.weekday(.wide)))
            .accessibilityValue(bar.minutes == 0 ? "Nothing" : NightFormat.duration(Double(bar.minutes) * 60))
        }
        .chartYScale(domain: 0...top)
        .chartYAxis {
            AxisMarks(position: .leading, values: [0, top / 2, top]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: Theme.Stroke.gridDash))
                    .foregroundStyle(Theme.hairline)
                AxisValueLabel {
                    if let minutes = value.as(Int.self), minutes > 0 {
                        Text(Self.axisLabel(minutes))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .frame(height: Theme.Size.chartHeight)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Listening, last 7 nights")
        .accessibilityValue(summary)
    }

    /// One sentence for VoiceOver before the bars: how many nights, the total and the longest.
    private var summary: String {
        let listened = bars.filter { $0.minutes > 0 }
        guard let longest = listened.max(by: { $0.minutes < $1.minutes }) else { return "Nothing played" }
        let total = NightFormat.duration(Double(listened.reduce(0) { $0 + $1.minutes }) * 60)
        let day = longest.isTonight ? "tonight" : longest.night.formatted(.dateTime.weekday(.wide))
        let nights = listened.count == 1 ? "1 night" : "\(listened.count) nights"
        return "\(nights), \(total) in all. Longest \(day), \(NightFormat.duration(Double(longest.minutes) * 60))"
    }

    /// "30m", "1h", "1.5h".
    private static func axisLabel(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let hours = Double(minutes) / 60
        return hours.formatted(.number.precision(.fractionLength(0...1))) + "h"
    }
}
