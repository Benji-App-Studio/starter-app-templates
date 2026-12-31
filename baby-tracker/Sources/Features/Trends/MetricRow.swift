import SwiftUI

/// A Trends row: the name, its value over the range and the change against the days before.
struct MetricRow: View {
    let metric: TrendMetric
    let range: TrendRange
    let book: TrendBook
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let current = metric.value(over: book.counted(range), book: book)
        let previous = metric.value(over: book.counted(range, offset: 1), book: book)
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        HStack(spacing: Theme.Spacing.sm) {
            KindBadge(icon: metric.icon, tint: metric.tint)
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(metric.title)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                    Text(current.map { metric.summary($0, unit: model.units.volume) } ?? "Nothing logged")
                        .font(Theme.Typeface.rowLabel.monospacedDigit())
                        .foregroundStyle(current == nil ? Theme.muted : Theme.ink)
                        .contentTransition(.numericText())
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                ChangeBadge(metric: metric, current: current, previous: previous)
            }
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
