import SwiftUI

/// "↑ 9m 23s" against the previous period, on the family's tint. Neutral ink: more sleep or more feeds
/// isn't good or bad by itself. With nothing logged before, the whole value counts as the change.
struct ChangeBadge: View {
    let metric: TrendMetric
    let current: Double?
    let previous: Double?
    @Environment(AppModel.self) private var model

    var body: some View {
        if let current {
            let change = current - (previous ?? 0)
            let text = metric.format(abs(change), unit: model.volumeUnit)
            let isSame = text == metric.format(0, unit: model.volumeUnit)
            HStack(spacing: 3) {
                Image(systemName: isSame ? "equal" : (change > 0 ? "arrow.up" : "arrow.down"))
                    .font(Theme.Typeface.micro.weight(.bold))
                Text(isSame ? "Same" : text)
                    .font(Theme.Typeface.callout.weight(.medium).monospacedDigit())
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, 3)
            .background(metric.tint, in: .rect(cornerRadius: Theme.Radius.field))
            .contentTransition(.numericText())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(isSame ? "Same as the previous period" : "\(change > 0 ? "Up" : "Down") \(text) from the previous period")
        }
    }
}
