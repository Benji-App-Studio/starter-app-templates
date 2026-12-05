import SwiftUI

/// "Last feeding · 9m ago" over the entry's detail line. Updates every minute.
struct LatestSummary: View {
    let card: CardKind
    let entry: LogEntry
    @Environment(AppModel.self) private var model

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            HStack(spacing: Theme.Spacing.sm) {
                ArtIcon(name: entry.kind.icon, size: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Last \(card.lastNoun) · \(Format.ago(entry.end ?? entry.start, now: context.date))")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text([EntrySummary.title(entry), EntrySummary.detail(entry, unit: model.volumeUnit, now: context.date)]
                        .filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
            .padding(.vertical, Theme.Spacing.xxs)
            .contentShape(.rect)
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the entry")
    }
}
