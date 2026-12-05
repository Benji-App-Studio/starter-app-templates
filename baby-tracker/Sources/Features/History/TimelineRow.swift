import SwiftUI

/// One entry on the day's timeline: time, a colored dot on a vertical line, and the summary.
struct TimelineRow: View {
    let entry: LogEntry
    let isLast: Bool
    let open: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        Button(action: open) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Text(Format.time(entry.start))
                    .font(Theme.Typeface.caption.monospacedDigit())
                    .foregroundStyle(Theme.secondary)
                    .frame(width: 64, alignment: .trailing)
                    .padding(.top, 10)
                VStack(spacing: 0) {
                    Circle()
                        .fill(entry.kind.barColor)
                        .frame(width: 12, height: 12)
                        .padding(.top, 12)
                    Rectangle()
                        .fill(isLast ? .clear : Theme.hairline)
                        .frame(width: 2)
                }
                HStack(spacing: Theme.Spacing.sm) {
                    ArtIcon(name: entry.kind.icon, size: 30)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(EntrySummary.title(entry))
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                        let detail = EntrySummary.detail(entry, unit: model.volumeUnit)
                        if !detail.isEmpty {
                            Text(detail)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                                .lineLimit(2)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(Theme.Spacing.sm)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                .padding(.bottom, Theme.Spacing.xs)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}
