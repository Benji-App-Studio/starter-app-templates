import SwiftUI

/// One saved entry as a full-width row: icon, "6:00 AM  Breakfast", a short bar for timed feeds, sleeps
/// and bottles, the details, and a chevron. Used by History, Trends entries and the growth list.
struct TimelineRow: View {
    let entry: LogEntry
    var showsDate = false
    let open: () -> Void
    @Environment(AppModel.self) private var model
    @State private var grown = false

    /// The bar's share of its full width: an hour of feeding or sleep, or 240 mL, fills it.
    private var fraction: Double? {
        switch entry.kind {
        case .breastfeed, .pump, .sleep, .parentSleep:
            return min(1, entry.duration() / 3600)
        case .combo:
            if entry.subtype == "bottle" { return entry.amountML.map { min(1, $0 / 240) } }
            return min(1, entry.duration() / 3600)
        case .bottle, .hydration:
            return entry.amountML.map { min(1, $0 / 240) }
        default:
            return nil
        }
    }

    var body: some View {
        Button(action: open) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                ArtIcon(name: entry.kind.icon, size: 36)
                    .padding(.top, 2)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(showsDate ? Format.dayTime(entry.start) : Format.time(entry.start))
                            .font(Theme.Typeface.body.monospacedDigit())
                        Text(EntrySummary.title(entry))
                            .font(Theme.Typeface.body)
                    }
                    .foregroundStyle(Theme.ink)
                    let detail = EntrySummary.detail(entry, unit: model.volumeUnit)
                    HStack(spacing: Theme.Spacing.xs) {
                        if let fraction, fraction > 0 {
                            Capsule()
                                .fill(entry.kind.seriesColor)
                                .frame(width: max(8, 96 * (grown ? fraction : 0)), height: 5)
                        }
                        if !detail.isEmpty {
                            Text(detail)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                                .lineLimit(3)
                                .multilineTextAlignment(.leading)
                        }
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .frame(maxHeight: .infinity)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .background(Theme.surface)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the entry")
        .onAppear { withAnimation(Motion.fill) { grown = true } }
    }
}
