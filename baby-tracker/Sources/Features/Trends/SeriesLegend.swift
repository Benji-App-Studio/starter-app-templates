import SwiftUI

/// Colored squares with a name and value: a column under a Trends row, a centered row under a chart.
struct SeriesLegend: View {
    enum Layout { case column, row }

    let metric: TrendMetric
    let parts: [TrendPart]
    let layout: Layout
    @Environment(AppModel.self) private var model

    var body: some View {
        switch layout {
        case .column:
            Grid(alignment: .leading, horizontalSpacing: Theme.Spacing.lg, verticalSpacing: Theme.Spacing.xs) {
                ForEach(parts) { part in
                    GridRow {
                        HStack(spacing: Theme.Spacing.xs) {
                            swatch(part.color)
                            Text(part.title)
                        }
                        Text(metric.format(part.value, unit: model.volumeUnit))
                            .monospacedDigit()
                            .gridColumnAlignment(.trailing)
                    }
                }
            }
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.ink)
        case .row:
            FlowLayout(spacing: Theme.Spacing.md) {
                ForEach(parts) { part in
                    HStack(spacing: Theme.Spacing.xs) {
                        swatch(part.color)
                        Text(part.title)
                        Text(metric.format(part.value, unit: model.volumeUnit))
                            .fontWeight(.semibold)
                            .monospacedDigit()
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.ink)
        }
    }

    private func swatch(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 4).fill(color).frame(width: 16, height: 16)
    }
}
