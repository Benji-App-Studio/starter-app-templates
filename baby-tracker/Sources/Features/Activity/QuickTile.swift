import SwiftUI

/// One activity to log with a tap: how long ago it was, what it was, and a plus. While its timer runs the
/// clock counts here and the plus becomes a stop.
struct QuickTile: View {
    let card: CardKind
    /// This card's entries of the last days, newest first.
    let entries: [LogEntry]
    let add: () -> Void
    let open: (LogEntry) -> Void
    let stop: (LogEntry) -> Void
    @Environment(AppModel.self) private var model

    private var running: LogEntry? { entries.first(where: \.isRunning) }
    private var latest: LogEntry? { entries.first { !$0.isRunning } }

    var body: some View {
        Button {
            if let running { open(running) } else { add() }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                ArtIcon(name: card.icon, size: 40)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap, alignment: .leading)
                Spacer(minLength: Theme.Spacing.sm)
                Text(card.title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                TimelineView(.periodic(from: .now, by: running == nil ? 60 : 1)) { timeline in
                    Text(headline(now: max(timeline.date, .now)))
                        .font(Theme.Typeface.cardTitle.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(2, reservesSpace: true)
            }
            .multilineTextAlignment(.leading)
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .background(card.tint.opacity(Theme.tileStrength))
            .background(Theme.surface)
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(running == nil ? "Logs a new entry" : "Opens the running timer")
        .overlay(alignment: .topTrailing) { corner.padding(Theme.Spacing.xs) }
        .sensoryFeedback(.impact(weight: .medium), trigger: running?.id)
    }

    @ViewBuilder
    private var corner: some View {
        if let running {
            Button { stop(running) } label: { TileMark(isRunning: true) }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Stop the \(running.kind.title.lowercased()) timer")
        } else {
            TileMark(isRunning: false, isLocked: model.isReadOnly)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private func headline(now: Date) -> String {
        if let running { return Format.clock(Int(running.duration(at: now))) }
        guard let latest else { return "Not yet" }
        let ago = Format.ago(latest.finish(at: now), now: now)
        return ago.sentenceStart
    }

    /// What helps with the next one: the side to start on, the last amount, wet or dirty.
    private var detail: String {
        if let running {
            guard let side = running.timerSide, side != .single else { return "Since \(Format.time(running.start))" }
            return "\(side.title) side"
        }
        guard let latest else { return card.emptyText }
        if latest.isAtBreast, let last = latest.lastSide, last != .single { return "Next side: \(last.other.title.lowercased())" }
        let detail = EntrySummary.detail(latest, units: model.units)
        return detail.isEmpty ? EntrySummary.title(latest) : detail
    }
}
