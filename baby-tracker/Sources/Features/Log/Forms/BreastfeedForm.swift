import SwiftUI

/// Two side timers with editable times, the "last side" tag, start time and total.
struct BreastfeedForm: View {
    @Bindable var draft: LogDraft
    /// Where the previous feed ended, shown until this feed has a side of its own.
    let previousSide: Side?
    let timerChanged: () -> Void
    @State private var editing: Side?

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                HStack(spacing: Theme.Spacing.lg) {
                    ForEach([Side.left, .right], id: \.self) { side in
                        TimerButton(
                            side: side,
                            seconds: draft.seconds(side, at: context.date),
                            isRunning: draft.timerSide == side,
                            isLastSide: (draft.lastSide ?? previousSide) == side,
                            toggle: { toggle(side) },
                            edit: { editing = side }
                        )
                    }
                }
            }
            .sensoryFeedback(.impact(weight: .medium), trigger: draft.timerSide)

            FormGroup {
                DateRow(label: "Start Time", date: $draft.start)
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    FormRow(label: "Total Time") {
                        Text(Format.duration(TimeInterval(draft.totalSeconds(at: context.date))))
                            .font(Theme.Typeface.body.monospacedDigit())
                            .foregroundStyle(Theme.secondary)
                            .contentTransition(.numericText())
                    }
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

    private func toggle(_ side: Side) {
        if draft.timerSide == side { draft.stopTimer() } else { draft.startTimer(side) }
        timerChanged()
    }
}
