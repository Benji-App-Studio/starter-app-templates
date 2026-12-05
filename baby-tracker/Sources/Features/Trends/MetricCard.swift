import SwiftUI

/// A metric tile: icon, name, the range average and a change badge against the previous period.
struct MetricCard: View {
    let metric: TrendMetric
    let range: TrendRange
    let entries: [LogEntry]
    @Environment(AppModel.self) private var model

    var body: some View {
        let current = metric.rangeValue(days: range.days(), entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes)
        let previous = metric.rangeValue(days: range.days(offset: 1), entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes)
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                ArtIcon(name: metric.icon, size: 26)
                Spacer()
                ChangeBadge(current: current, previous: previous)
            }
            Text(metric.title)
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.secondary)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
            Text(current.map { metric.format($0, unit: model.volumeUnit) } ?? "–")
                .font(Theme.Typeface.metric)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(metric.isPerSession ? "per session" : "per day")
                .font(Theme.Typeface.micro)
                .foregroundStyle(Theme.muted)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(radius: Theme.Radius.control)
        .accessibilityElement(children: .combine)
    }
}
