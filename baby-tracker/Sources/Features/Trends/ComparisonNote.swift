import SwiftUI

/// "2 more sessions than the previous 7 days". Says nothing when there is nothing to compare with.
struct ComparisonNote: View {
    let metric: TrendMetric
    let range: TrendRange
    let current: Double?
    let previous: Double?
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let current, let previous {
            let change = current - previous, unit = model.units.volume
            let amount = metric.format(abs(change), unit: unit)
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
            layout {
                ChangeBadge(metric: metric, current: current, previous: previous)
                Text(amount == metric.format(0, unit: unit) ? "as \(range.previousPhrase)" : "\(change > 0 ? "more" : "less") than \(range.previousPhrase)")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
            }
            .accessibilityElement(children: .combine)
        }
    }
}
