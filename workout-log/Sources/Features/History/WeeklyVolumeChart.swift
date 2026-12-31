import Charts
import SwiftUI

/// Volume per week for the last eight weeks: past weeks in quiet steel, this week in chalk amber, on
/// a dashed grid labelled with condensed numbers. With nothing logged the frame stays (week labels
/// and grid) without numbers on the axis.
struct WeeklyVolumeChart: View {
    let weeks: [WeekVolume]
    let units: WeightUnit

    /// Every second week, counted back from this one, so the dates never touch.
    private var labelled: Set<String> {
        Set(weeks.reversed().enumerated().filter { $0.offset.isMultiple(of: 2) }.map { Formats.shortDate($0.element.start) })
    }

    private var isEmpty: Bool { weeks.allSatisfy { $0.volumeKg == 0 } }

    var body: some View {
        DrawOnAppear { drawn in
            chart(drawn)
        }
    }

    /// The bars stand up from the base line as `drawn` goes to 1.
    private func chart(_ drawn: Double) -> some View {
        Chart(weeks) { week in
            BarMark(
                x: .value("Week", Formats.shortDate(week.start)),
                y: .value("Volume", units.fromKilograms(week.volumeKg) * drawn),
                width: .ratio(Theme.Size.barShare)
            )
            .foregroundStyle(week.isCurrent ? Theme.accent : Theme.chartQuiet)
            .clipShape(.rect(cornerRadius: Theme.Radius.small))
        }
        .chartYScale(domain: 0...max(1, weeks.map { units.fromKilograms($0.volumeKg) }.max() ?? 1))
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel {
                    if let label = value.as(String.self), labelled.contains(label) {
                        Text(label)
                            .font(Theme.Typeface.axis)
                            .foregroundStyle(label == weeks.last.map { Formats.shortDate($0.start) } ? Theme.accent : Theme.muted)
                            .fixedSize()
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
