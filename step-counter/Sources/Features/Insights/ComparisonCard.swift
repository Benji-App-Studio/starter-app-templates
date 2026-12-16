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
                if let change = comparison.change, isLevel(change) {
                    Image(systemName: "equal")
                        .font(.body.weight(.bold))
                        .accessibilityHidden(true)
                    Text("Level")
                        .font(Theme.Typeface.number)
                } else if let change = comparison.change {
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
            .foregroundStyle(comparison.change.map { isLevel($0) ? Theme.secondary : $0 >= 0 ? Theme.mint : Theme.Metric.calories } ?? Theme.secondary)
            row(comparison.nowLabel, comparison.now, tint: metric.color)
            row(comparison.beforeLabel, comparison.before, tint: Theme.muted)
            if comparison.change != nil {
                Text(sentence)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card()
    }

    /// Under half a percent either way reads as level, never as "-0%".
    private func isLevel(_ change: Double) -> Bool { abs(change) < 0.005 }

    /// "That's 581 steps more than the week before."
    private var sentence: String {
        let difference = comparison.now - comparison.before
        if let change = comparison.change, isLevel(change) {
            return "Right in line with \(comparison.beforeLabel.lowercased())."
        }
        let amount = metric == .minutes ? metric.format(abs(difference)) : "\(metric.format(abs(difference))) \(unit)"
        return "That's \(amount) \(difference > 0 ? "more" : "fewer") than \(comparison.beforeLabel.lowercased())."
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
