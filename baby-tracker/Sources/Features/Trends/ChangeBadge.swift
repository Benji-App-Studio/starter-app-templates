import SwiftUI

/// "↑ 9m 23s" against the days before, on the family's tint. Neutral ink: more sleep or more feeds is not
/// good or bad by itself. Without anything to compare with it stays away.
struct ChangeBadge: View {
    let metric: TrendMetric
    let current: Double?
    let previous: Double?
    @Environment(AppModel.self) private var model

    var body: some View {
        if let current, let previous {
            let change = current - previous
            let text = metric.format(abs(change), unit: model.units.volume)
            let isSame = text == metric.format(0, unit: model.units.volume)
            HStack(spacing: 3) {
                Image(systemName: isSame ? "equal" : change > 0 ? "arrow.up" : "arrow.down")
                    .font(Theme.Typeface.micro.weight(.bold))
                Text(isSame ? "Same" : text)
                    .font(Theme.Typeface.caption.weight(.medium).monospacedDigit())
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, 3)
            .background(metric.tint.opacity(Theme.badgeStrength), in: .capsule)
            .contentTransition(.numericText())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(isSame ? "The same as before" : "\(change > 0 ? "Up" : "Down") \(text)")
        }
    }
}
