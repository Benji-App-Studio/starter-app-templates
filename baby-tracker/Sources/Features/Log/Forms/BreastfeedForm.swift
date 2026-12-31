import SwiftUI

/// Two sides with their timers, then the start and the total. A tap on the other side hands the feed over.
struct BreastfeedForm: View {
    @Bindable var draft: LogDraft
    /// The side the previous feed ended on.
    let previousSide: Side?
    let timerChanged: () -> Void
    @State private var editing: Side?
    @Namespace private var field
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        FormGroup {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    ForEach([Side.left, .right], id: \.self) { side in
                        SideTimer(
                            side: side,
                            seconds: draft.seconds(side, at: context.date),
                            isRunning: draft.timerSide == side,
                            isLast: lastSide(at: context.date) == side,
                            field: field,
                            toggle: { toggle(side) },
                            edit: { editing = side }
                        )
                    }
                }
            }
            .dynamicTypeSize(...Theme.Typeface.limit)
            .padding([.horizontal, .top], Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xxs)
            .animation(Motion.reduced(Motion.handOver, reduceMotion: reduceMotion), value: draft.timerSide)
            .sensoryFeedback(.impact(weight: .medium), trigger: draft.timerSide)

            LogDateRow(label: "Start time", date: $draft.start)
            TotalTimeRow(draft: draft)
        }
        .sheet(item: $editing) { side in
            DurationSheet(title: "\(side.title) side", seconds: side == .right ? draft.rightSeconds : draft.leftSeconds) { value in
                if side == .right { draft.rightSeconds = value } else { draft.leftSeconds = value }
                if draft.lastSide == nil { draft.lastSide = side }
            }
        }
    }

    /// The side to call "last": never the one running now. While a side runs, the other side is it when it
    /// was used earlier in this feed, else the previous feed's side. At rest, the side this feed last used,
    /// else the previous feed's.
    private func lastSide(at now: Date) -> Side? {
        guard let running = draft.timerSide else { return draft.lastSide ?? previousSide }
        if draft.seconds(running.other, at: now) > 0 { return running.other }
        return previousSide == running ? nil : previousSide
    }

    private func toggle(_ side: Side) {
        if draft.timerSide == side { draft.stopTimer() } else { draft.startTimer(side) }
        timerChanged()
    }
}
