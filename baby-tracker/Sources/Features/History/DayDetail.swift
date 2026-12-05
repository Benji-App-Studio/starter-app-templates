import SwiftUI

/// The chosen day: a summary row per kind ("Breastfeed 3 · 42m total…") and a timeline of every entry.
struct DayDetail: View {
    let day: Date
    let entries: [LogEntry]
    let open: (LogEntry) -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            if entries.isEmpty {
                EmptyNote(icon: "icon-story", title: "Nothing logged \(Format.day(day) == "Today" ? "today" : "this day")",
                          message: "Entries you save on the Activity tab show up here, day by day.")
                    .cardSurface()
            } else {
                VStack(spacing: 0) {
                    ForEach(DayStats.summary(entries, unit: model.volumeUnit), id: \.kind) { row in
                        HStack(spacing: Theme.Spacing.sm) {
                            ArtIcon(name: row.kind.icon, size: 32)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(row.kind.title) \(row.count)")
                                    .font(Theme.Typeface.callout.weight(.semibold))
                                    .foregroundStyle(Theme.ink)
                                if !row.detail.isEmpty {
                                    Text(row.detail)
                                        .font(Theme.Typeface.caption)
                                        .foregroundStyle(Theme.secondary)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.sm)
                        .accessibilityElement(children: .combine)
                    }
                }
                .cardSurface()

                SectionLabel(text: "Timeline")
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(entries.sorted { $0.start > $1.start }) { entry in
                        TimelineRow(entry: entry, isLast: entry.id == entries.min { $0.start < $1.start }?.id) { open(entry) }
                    }
                }
            }
        }
    }
}
