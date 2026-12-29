import SwiftUI

/// Time to go, ticking by itself. Held still by a pause; past the end it counts up while the oven
/// stays on, or says the batch is ready.
struct ActivityClock: View {
    let state: FocusActivityAttributes.ContentState
    let isDone: Bool

    var body: some View {
        clock
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
            .lineLimit(1)
            .minimumScaleFactor(Theme.Typeface.fit)
    }

    @ViewBuilder
    private var clock: some View {
        if let held = state.heldAt {
            Text(Duration.seconds(max(held, 0)), format: .time(pattern: .minuteSecond))
        } else if state.keepsBaking {
            Text(state.endsAt, style: .timer)
        } else if isDone {
            Text("DONE!")
        } else {
            Text(timerInterval: state.startedAt...max(state.endsAt, state.startedAt), countsDown: true)
        }
    }
}
