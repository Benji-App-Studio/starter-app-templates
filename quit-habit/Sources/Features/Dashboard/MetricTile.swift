import SwiftUI

/// One figure on the dashboard: symbol, value, label.
struct MetricTile: View {
    let metric: Metric
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(systemName: metric.symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.accentInk)
            Text(value)
                .font(Theme.Typeface.figure)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.figure)
                .monospacedDigit()
            Text(metric.shortTitle)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
