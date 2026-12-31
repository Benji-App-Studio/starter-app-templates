import SwiftUI

/// One saved entry: its drawing on the family's tint, what it was, and when, from start to end for
/// everything that has a length. Used by Activity, History, Trends and Growth.
struct TimelineRow: View {
    let entry: LogEntry
    /// True in a list that has no day above it.
    var showsDate = false
    let open: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    /// "9:10 – 10:02 PM", "3:14 PM", and nothing but the day for things that have no time.
    private var time: String {
        if entry.kind.isAllDay { return showsDate ? Format.day(entry.start) : "" }
        let clock = entry.isRunning ? "Since \(Format.time(entry.start))" : Format.span(entry.start, entry.finish())
        return showsDate ? "\(Format.day(entry.start)), \(clock)" : clock
    }

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs))
        Button(action: open) {
            HStack(spacing: Theme.Spacing.sm) {
                KindBadge(kind: entry.kind)
                VStack(alignment: .leading, spacing: 2) {
                    layout {
                        Text(EntrySummary.title(entry))
                            .font(Theme.Typeface.rowLabel)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(time)
                            .font(Theme.Typeface.caption.monospacedDigit())
                            .foregroundStyle(Theme.secondary)
                    }
                    if entry.isRunning {
                        TimelineView(.periodic(from: entry.start, by: 1)) { detail(at: $0.date) }
                    } else {
                        detail(at: .now)
                    }
                }
                .multilineTextAlignment(.leading)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the entry")
    }

    @ViewBuilder
    private func detail(at now: Date) -> some View {
        let text = EntrySummary.detail(entry, units: model.units, now: now)
        if !text.isEmpty {
            Text(text)
                .font(Theme.Typeface.callout.monospacedDigit())
                .foregroundStyle(Theme.secondary)
                .lineLimit(3)
        }
    }
}
