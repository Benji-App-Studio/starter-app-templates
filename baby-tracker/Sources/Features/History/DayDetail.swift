import SwiftUI

/// The chosen day: a row per kind ("Breastfeed 1", "9m 23s total" …) and a full-width timeline of every entry.
struct DayDetail: View {
    let day: Date
    let entries: [LogEntry]
    /// False when the profile has never saved anything, which gets a warmer first-run message.
    let hasHistory: Bool
    let open: (LogEntry) -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if entries.isEmpty {
                empty
            } else {
                ForEach(DayStats.summary(entries, unit: model.volumeUnit), id: \.kind) { row in
                    summaryRow(kind: row.kind, count: row.count, detail: row.detail)
                }
                Text("Timeline")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.section)
                    .padding(.bottom, Theme.Spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
                ForEach(entries.sorted { $0.start > $1.start }) { entry in
                    TimelineRow(entry: entry) { open(entry) }
                }
            }
        }
    }

    private func summaryRow(kind: LogKind, count: Int, detail: String) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            ArtIcon(name: kind.icon, size: 40)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(kind.title)
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(Theme.ink)
                    Text("\(count)")
                        .font(Theme.Typeface.callout.weight(.medium).monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 1)
                        .background(kind.tint, in: .rect(cornerRadius: Theme.Radius.field))
                }
                ForEach(detail.components(separatedBy: ", ").filter { !$0.isEmpty }, id: \.self) { line in
                    Text(line)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
        .background(Theme.surface)
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }

    private var empty: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text(hasHistory ? "No activity" : "You don't have any saved entries")
                .font(hasHistory ? Theme.Typeface.title : Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            if !hasHistory {
                Text("Log a feed, nap or diaper from the Activity tab and it will show up here, day by day.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                PrimaryButton(title: "Start tracking") { model.tab = .activity }
                    .frame(maxWidth: 220)
                    .padding(.top, Theme.Spacing.xs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.xl)
        .padding(.top, Theme.Spacing.section * 1.5)
    }
}
