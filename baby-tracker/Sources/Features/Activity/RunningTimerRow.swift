import SwiftUI

/// A card's body while its timer runs: art, "Feeding · Left" over the start time, and the live clock.
/// Tap to open and stop it.
struct RunningTimerRow: View {
    let entry: LogEntry
    let open: () -> Void

    private var lead: String {
        switch entry.kind {
        case .sleep, .parentSleep: "Sleeping"
        case .pump: "Pumping"
        default: "Feeding"
        }
    }

    private var side: String? {
        guard let side = entry.timerSide, side != .single else { return nil }
        return side.title.lowercased()
    }

    var body: some View {
        Button(action: open) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Theme.Spacing.sm) { label; Spacer(minLength: Theme.Spacing.xs); clock(context.date) }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) { label; clock(context.date) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(entry.kind.title) timer running")
        .accessibilityHint("Opens the timer")
    }

    private var label: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ArtIcon(name: entry.kind.icon, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(lead)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                Text("Started \(Format.time(entry.start))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
    }

    private func clock(_ now: Date) -> some View {
        StatementText(statement: CardStatement(value: Format.clock(Int(entry.duration(at: now))), caption: side))
    }
}
