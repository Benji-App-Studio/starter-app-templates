import SwiftUI

/// The clock and its buttons while a session or break runs. In a focus session's first seconds the
/// button takes it back for free; then it pauses, or asks before burning the batch. Past the end,
/// with the oven still on, the one button takes the batch out.
struct RunningBar: View {
    @Environment(RoomStore.self) private var room
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let session: TimerSession
    let onCancel: () -> Void
    let onPause: () -> Void
    let onResume: () -> Void
    let onStop: () -> Void
    let onTakeOut: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            if isFocus { BakeProgress(session: session) }
            Countdown(session: session, tint: isFocus ? Theme.onColor : Theme.onSky)
                .opacity(session.isPaused ? Theme.Opacity.locked : 1)
            buttons
                .transition(.opacity)
                // One height for every button, so the clock never jumps.
                .frame(height: Theme.Size.button + Theme.Edge.button)
        }
        .animation(Motion.quick, value: session.isPaused)
        .animation(Motion.step, value: session.isOvertime)
    }

    @ViewBuilder
    private var buttons: some View {
        if session.isOvertime {
            Button("TAKE THEM OUT", action: onTakeOut)
                .buttonStyle(.compact(.sage))
        } else {
            TimelineView(.periodic(from: session.startedAt, by: 1)) { context in
                let left = Economy.cancelWindow - Int(context.date.timeIntervalSince(session.startedAt))
                if isFocus, left > 0, !session.isPaused {
                    Button(action: onCancel) {
                        Text("CANCEL (\(left))")
                            .contentTransition(.numericText(countsDown: true))
                            .animation(reduceMotion ? nil : Motion.quick, value: left)
                    }
                    .buttonStyle(.compact(.coral))
                } else {
                    HStack(spacing: Theme.Spacing.sm) {
                        if session.isPaused {
                            Button("CARRY ON", action: onResume).buttonStyle(.pair(.sage))
                        } else if canPause {
                            Button("PAUSE", action: onPause).buttonStyle(.pair(.cream))
                        }
                        Button(isFocus ? "STOP BAKING" : "END BREAK", action: onStop).buttonStyle(.pair(.coral))
                    }
                    .frame(maxWidth: canPause ? Theme.Size.pairButton * 2 + Theme.Spacing.sm : Theme.Size.compactButton)
                }
            }
        }
    }

    private var isFocus: Bool { session.phase == .focus }
    private var canPause: Bool { !isFocus || !room.state.strict || session.isPaused }
}
