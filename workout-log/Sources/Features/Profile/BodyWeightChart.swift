import Charts
import SwiftUI

/// Weigh-ins over time as a line, in the user's units, with the target as a dashed rule.
struct BodyWeightChart: View {
    let entries: [BodyWeightEntry]
    let targetKg: Double
    let units: WeightUnit

    var body: some View {
        let values = entries.map { units.display($0.kg) }
        let target = units.display(targetKg)
        let low = (values + [target]).min() ?? 0
        let high = (values + [target]).max() ?? 0
        let pad = max((high - low) * 0.15, units.step)
        Chart {
            ForEach(entries, id: \.persistentModelID) { entry in
                LineMark(x: .value("Date", entry.date), y: .value("Weight", units.display(entry.kg)))
                    .foregroundStyle(Theme.select)
                    .lineStyle(StrokeStyle(lineWidth: Theme.Line.chart))
                    .interpolationMethod(.monotone)
                PointMark(x: .value("Date", entry.date), y: .value("Weight", units.display(entry.kg)))
                    .foregroundStyle(Theme.select)
            }
            RuleMark(y: .value("Target", target))
                .foregroundStyle(Theme.gold)
                .lineStyle(StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.dash))
                .annotation(position: .top, alignment: .leading) {
                    Text("Target").font(Theme.Typeface.axis).foregroundStyle(Theme.gold)
                }
        }
        .chartPlotStyle { $0.plotSweep() }
        // The latest point keeps clear of the numbers on the right.
        .chartXScale(range: .plotDimension(startPadding: Theme.Spacing.xs, endPadding: Theme.Spacing.sm))
        .chartYScale(domain: (low - pad)...(high + pad))
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                    .font(Theme.Typeface.axis)
                    .foregroundStyle(Theme.muted)
            }
        }
        .chartYAxis {
            AxisMarks { _ in
                AxisGridLine().foregroundStyle(Theme.hairline)
                AxisValueLabel().font(Theme.Typeface.axis).foregroundStyle(Theme.muted)
            }
        }
        .frame(height: Theme.Size.chart)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        guard let first = entries.first, let last = entries.last else { return "No weigh-ins yet" }
        return "Body weight from \(Formats.weight(first.kg, units)) to \(Formats.weight(last.kg, units)), target \(Formats.weight(targetKg, units))"
    }
}
