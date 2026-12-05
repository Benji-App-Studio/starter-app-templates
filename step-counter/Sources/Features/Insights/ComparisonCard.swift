import SwiftUI

/// This period against the one before it.
struct ComparisonCard: View {
    let metric: MetricKind
    let current: Double
    let previous: Double
    let unit: String

    private var change: Double? {
        previous > 0 ? (current - previous) / previous : nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Compared with the period before")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                if let change {
                    Image(systemName: change >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.body.weight(.bold))
                    Text(change.formatted(.percent.precision(.fractionLength(0))))
                        .font(Theme.Typeface.number)
                        .monospacedDigit()
                } else {
                    Text("No earlier data")
                        .font(Theme.Typeface.callout)
                }
            }
            .foregroundStyle(change.map { $0 >= 0 ? Theme.mint : Theme.Metric.calories } ?? Theme.secondary)
            row("Now", current)
            row("Before", previous)
        }
        .card()
    }

    private func row(_ title: String, _ value: Double) -> some View {
        let top = max(current, previous, 1)
        return VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack {
                Text(title)
                Spacer()
                Text("\(metric.format(value)) \(unit)")
                    .monospacedDigit()
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            Meter(value: value / top, tint: title == "Now" ? metric.color : Theme.muted, height: Theme.Size.meter)
        }
        .accessibilityElement(children: .combine)
    }
}
