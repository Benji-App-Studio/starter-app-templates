import SwiftUI

/// A Trends row: icon, the metric name in serif, the range value, what it's made of, and a change badge.
struct MetricRow: View {
    let metric: TrendMetric
    let range: TrendRange
    let entries: [LogEntry]
    @Environment(AppModel.self) private var model

    var body: some View {
        let days = range.days()
        let current = metric.rangeValue(days: days, entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes)
        let previous = metric.rangeValue(days: range.days(offset: 1), entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes)
        let parts = metric.breakdown(days: days, entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes)
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            ArtIcon(name: metric.icon, size: 44)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline) {
                    Text(metric.title)
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                }
                HStack(alignment: .firstTextBaseline) {
                    Text(current.map { metric.summary($0, unit: model.volumeUnit) } ?? "No entries")
                        .font(Theme.Typeface.body.monospacedDigit())
                        .foregroundStyle(current == nil ? Theme.muted : Theme.ink)
                        .contentTransition(.numericText())
                    Spacer(minLength: Theme.Spacing.xs)
                    ChangeBadge(metric: metric, current: current, previous: previous)
                }
                if !parts.isEmpty {
                    SeriesLegend(metric: metric, parts: parts, layout: .column)
                        .padding(.top, Theme.Spacing.xs)
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
        .background(Theme.surface)
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
