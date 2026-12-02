import Charts
import SwiftUI

/// Calories per day as square bars against a dashed target line. Today is the one accent bar; on a
/// past day over target only the part above the line is printed in the over color. The x value is
/// the day key as text, so every day gets its own evenly spaced slot.
struct DailyBarChart: View {
    let days: [ChartDay]
    let target: Int
    let today: Int

    private var maxValue: Int {
        max(Int(Double(target) * Theme.Chart.headroom), days.map(\.calories).max() ?? 0)
    }

    /// Every y value is an Int, so the axis labels read back as Int.
    private var stubHeight: Int {
        max(1, Int(Double(maxValue) * Theme.Chart.stub))
    }

    var body: some View {
        Chart {
            ForEach(days) { entry in
                let x = String(entry.day)
                if entry.calories == 0 {
                    BarMark(x: .value("Day", x), y: .value("Calories", stubHeight), width: .ratio(Theme.Chart.barRatio))
                        .foregroundStyle(Theme.track)
                } else if entry.day == today {
                    BarMark(x: .value("Day", x), y: .value("Calories", entry.calories), width: .ratio(Theme.Chart.barRatio))
                        .foregroundStyle(Theme.accent)
                } else {
                    BarMark(x: .value("Day", x), y: .value("Calories", min(entry.calories, target)), width: .ratio(Theme.Chart.barRatio))
                        .foregroundStyle(Theme.ink)
                    if entry.calories > target {
                        BarMark(x: .value("Day", x), y: .value("Calories", entry.calories - target), width: .ratio(Theme.Chart.barRatio))
                            .foregroundStyle(Theme.over)
                    }
                }
            }
            RuleMark(y: .value("Target", target))
                .foregroundStyle(Theme.secondary)
                .lineStyle(Theme.Chart.targetLine)
        }
        .chartYScale(domain: 0...maxValue)
        .chartYAxis {
            AxisMarks(position: .trailing, values: [0, target]) { value in
                AxisValueLabel {
                    if let calories = value.as(Int.self) {
                        Text(calories, format: .number)
                            .font(Theme.Typeface.gramsSmall)
                            .foregroundStyle(Theme.secondary)
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel {
                    if let text = value.as(String.self), let day = Int(text) {
                        Text(DayKey.dayOfMonth(day), format: .number)
                            .font(Theme.Typeface.gramsSmall.weight(day == today ? .heavy : .regular))
                            .foregroundStyle(day == today ? Theme.accentInk : Theme.secondary)
                    }
                }
            }
        }
        .frame(height: Theme.Size.chartHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Calories per day for the last \(days.count) days")
        .accessibilityValue(summary)
    }

    private var summary: String {
        let logged = days.filter { $0.calories > 0 }
        guard !logged.isEmpty else { return "Nothing logged yet." }
        let over = logged.count(where: { $0.calories > target })
        let average = logged.reduce(0) { $0 + $1.calories } / logged.count
        return "\(logged.count) days logged, averaging \(average.formatted()) calories. "
            + "\(over) over the \(target.formatted()) calorie target."
    }
}
