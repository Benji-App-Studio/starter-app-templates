import SwiftUI

/// Two side timers with editable times and the "last side" tag, then start time and total.
struct BreastfeedForm: View {
    @Bindable var draft: LogDraft
    /// The side the previous feed ended on.
    let previousSide: Side?
    let timerChanged: () -> Void
    @State private var editing: Side?

    var body: some View {
        FormGroup {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    ForEach([Side.left, .right], id: \.self) { side in
                        SideTimer(
                            side: side,
                            seconds: draft.seconds(side, at: context.date),
                            isRunning: draft.timerSide == side,
                            isTagged: taggedSide(at: context.date) == side,
                            tint: draft.kind.tint,
                            toggle: { toggle(side) },
                            edit: { editing = side }
                        )
                    }
                }
            }
            .ledgerSection(vertical: Theme.Spacing.lg)
            .sensoryFeedback(.impact(weight: .medium), trigger: draft.timerSide)

            LogDateRow(label: "Start Time", date: $draft.start)
            TimelineView(.periodic(from: .now, by: 1)) { context in
                FormRow(label: "Total Time") {
                    Text(Format.duration(TimeInterval(draft.totalSeconds(at: context.date))))
                        .font(Theme.Typeface.callout.monospacedDigit())
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText())
                }
            }
        }
        .sheet(item: $editing) { side in
            DurationSheet(title: "\(side.title) side", seconds: side == .right ? draft.rightSeconds : draft.leftSeconds) { value in
                if side == .right { draft.rightSeconds = value } else { draft.leftSeconds = value }
                if draft.lastSide == nil { draft.lastSide = side }
            }
        }
    }

    /// The side to tag "last side": never the one running now. While a side runs, the other side is
    /// tagged if it was used earlier in this feed, else the previous feed's side. At rest, the side this
    /// feed last used, else the previous feed's.
    private func taggedSide(at now: Date) -> Side? {
        guard let running = draft.timerSide else { return draft.lastSide ?? previousSide }
        let other: Side = running == .left ? .right : .left
        if draft.seconds(other, at: now) > 0 { return other }
        return previousSide == running ? nil : previousSide
    }

    private func toggle(_ side: Side) {
        if draft.timerSide == side { draft.stopTimer() } else { draft.startTimer(side) }
        timerChanged()
    }
}
