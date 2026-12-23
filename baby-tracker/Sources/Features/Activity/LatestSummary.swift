import SwiftUI

/// The body of a card that has entries: art, serif "Last feeding" over "9m ago", and the big statement
/// on the right ("right / last side", "dirty", "120 mL"). Compact cards (firsts, journal) show a line instead.
struct LatestSummary: View {
    let card: CardKind
    let entry: LogEntry
    @Environment(AppModel.self) private var model

    private var lead: String {
        entry.kind.isSleep && entry.end != nil ? "Woke up" : "Last \(card.lastNoun)"
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            Group {
                if card.usesCompactLatest {
                    compact
                } else {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: Theme.Spacing.sm) { label(now: context.date); Spacer(minLength: Theme.Spacing.xs); statement(.center) }
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) { label(now: context.date); statement(.leading) }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the entry")
    }

    private func label(now: Date) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            ArtIcon(name: entry.kind.icon, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(lead)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                Text(Format.ago(entry.end ?? entry.start, now: now))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
    }

    @ViewBuilder
    private func statement(_ alignment: HorizontalAlignment) -> some View {
        if let statement = CardStatement.make(entry, unit: model.volumeUnit) {
            StatementText(statement: statement, alignment: alignment)
        }
    }

    private var compact: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ArtIcon(name: entry.kind.icon, size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text([EntrySummary.title(entry), EntrySummary.detail(entry, unit: model.volumeUnit)]
                    .filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Text(Format.dayTime(entry.start))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Theme.secondary)
        }
    }
}
