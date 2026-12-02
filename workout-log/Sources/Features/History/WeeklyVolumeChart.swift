import Charts
import SwiftUI

/// Volume per week for the last eight weeks: past weeks in quiet steel, this week in chalk amber, on
/// a dashed grid labelled with condensed numbers. With nothing logged the frame stays (week labels
/// and grid) without numbers on the axis.
struct WeeklyVolumeChart: View {
    let weeks: [WeekVolume]
    let units: WeightUnit

    private var isEmpty: Bool { weeks.allSatisfy { $0.volumeKg == 0 } }

    var body: some View {
        Chart(weeks) { week in
            BarMark(
                x: .value("Week", Formats.shortDate(week.start)),
                y: .value("Volume", units.fromKilograms(week.volumeKg)),
                width: .ratio(Theme.Size.barShare)
            )
            .foregroundStyle(week.isCurrent ? Theme.accent : Theme.chartQuiet)
            .clipShape(.rect(cornerRadius: Theme.Radius.small))
        }
        .chartYScale(domain: 0...max(1, weeks.map { units.fromKilograms($0.volumeKg) }.max() ?? 1))
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel {
                    if let label = value.as(String.self) {
                        Text(label)
                            .font(Theme.Typeface.axis)
                            .foregroundStyle(label == weeks.last.map { Formats.shortDate($0.start) } ? Theme.accent : Theme.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(Theme.Fit.label)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.dash))
                    .foregroundStyle(Theme.hairline)
                AxisValueLabel {
                    if !isEmpty, let number = value.as(Double.self) {
                        Text(Int(number.rounded()).formatted(.number.notation(.compactName)))
                            .font(Theme.Typeface.axis)
                            .foregroundStyle(Theme.muted)
                    }
                }
            }
        }
        .frame(height: Theme.Size.chart)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Weekly volume, last eight weeks")
        .accessibilityValue(summary)
    }

    private var summary: String {
        guard !isEmpty else { return "Nothing logged in the last eight weeks" }
        return weeks.map { "\(Formats.shortDate($0.start)): \(Formats.volume($0.volumeKg, units)) \(units.rawValue)" }.joined(separator: ", ")
    }
}
