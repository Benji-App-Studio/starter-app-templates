import SwiftUI

/// The countdown and its one button while a session or break runs. In a focus session's first
/// seconds the button takes it back for free; after that it asks before burning the batch.
struct RunningBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let session: TimerSession
    let onCancel: () -> Void
    let onStop: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Countdown(endsAt: session.endsAt, tint: session.phase == .focus ? Theme.onColor : Theme.onSky)
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let elapsed = Int(context.date.timeIntervalSince(session.startedAt))
                let left = Economy.cancelWindow - elapsed
                if session.phase == .focus, left > 0 {
                    Button(action: onCancel) {
                        Text("CANCEL (\(left))")
                            .contentTransition(.numericText(countsDown: true))
                            .animation(reduceMotion ? nil : Motion.quick, value: left)
                    }
                    .buttonStyle(.ink(.cream, fullWidth: false))
                } else {
                    Button(session.phase == .focus ? "STOP BAKING" : "END BREAK", action: onStop)
                        .buttonStyle(.ink(.coral, fullWidth: false))
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
