import SwiftUI

/// Under a chart: what the colours mean, with each part's own value.
struct SeriesLegend: View {
    let metric: TrendMetric
    let parts: [TrendPart]
    @Environment(AppModel.self) private var model

    var body: some View {
        FlowLayout(spacing: Theme.Spacing.md) {
            ForEach(parts) { part in
                HStack(spacing: Theme.Spacing.xs) {
                    Circle().fill(part.color).frame(width: 12, height: 12)
                    Text(part.title)
                    Text(metric.format(part.value, unit: model.units.volume))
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
