import SwiftUI

/// An earlier entry inside an expanded card: time, title and detail.
struct CardEntryRow: View {
    let entry: LogEntry
    let open: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        Button(action: open) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                Text(Format.time(entry.start))
                    .font(Theme.Typeface.caption.monospacedDigit())
                    .foregroundStyle(Theme.secondary)
                    .frame(width: 68, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text(EntrySummary.title(entry))
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                    Text(EntrySummary.detail(entry, unit: model.volumeUnit))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.minTap)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
