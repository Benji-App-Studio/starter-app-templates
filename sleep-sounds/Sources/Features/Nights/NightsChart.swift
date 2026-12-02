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
            .foregroundStyle(bar.isTonight ? Theme.accent : Theme.accent.opacity(0.32))
            .accessibilityLabel(bar.isTonight ? "Tonight" : bar.night.formatted(.dateTime.weekday(.wide)))
            .accessibilityValue(bar.minutes == 0 ? "Nothing" : NightFormat.duration(Double(bar.minutes) * 60))
        }
        .chartYScale(domain: 0...top)
        .chartYAxis {
            AxisMarks(position: .leading, values: [0, top / 2, top]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [2, 4]))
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
    }

    /// "30m", "1h", "1.5h".
    private static func axisLabel(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let hours = Double(minutes) / 60
        return hours.formatted(.number.precision(.fractionLength(0...1))) + "h"
    }
}
