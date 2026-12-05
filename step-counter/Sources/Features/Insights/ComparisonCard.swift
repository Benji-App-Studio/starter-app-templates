import SwiftUI

/// This period against the one before it, like against like.
struct ComparisonCard: View {
    let metric: MetricKind
    let comparison: PeriodComparison
    let unit: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(comparison.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                if let change = comparison.change {
                    Image(systemName: change >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.body.weight(.bold))
                        .accessibilityHidden(true)
                    Text(change.formatted(.percent.precision(.fractionLength(0)).sign(strategy: .always())))
                        .font(Theme.Typeface.number)
                        .monospacedDigit()
                } else {
                    Text("No earlier data")
                        .font(Theme.Typeface.callout)
                }
            }
            .foregroundStyle(comparison.change.map { $0 >= 0 ? Theme.mint : Theme.Metric.calories } ?? Theme.secondary)
            row(comparison.nowLabel, comparison.now, tint: metric.color)
            row(comparison.beforeLabel, comparison.before, tint: Theme.muted)
        }
        .card()
    }

    private func row(_ title: String, _ value: Double, tint: Color) -> some View {
        let top = max(comparison.now, comparison.before, 1)
        return VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack {
                Text(title)
                Spacer()
                Text("\(metric.format(value)) \(unit)")
                    .monospacedDigit()
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            Meter(value: value / top, tint: tint, height: Theme.Size.meter)
        }
        .accessibilityElement(children: .combine)
    }
}
