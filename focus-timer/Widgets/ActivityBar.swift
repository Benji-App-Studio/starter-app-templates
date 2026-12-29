import SwiftUI

/// The baking bar, filling by itself until the end.
struct ActivityBar: View {
    let state: FocusActivityAttributes.ContentState
    let isDone: Bool

    var body: some View {
        Group {
            if isDone {
                ProgressView(value: 1)
            } else if let held = state.heldAt {
                ProgressView(value: 1 - min(max(held / max(state.endsAt.timeIntervalSince(state.startedAt), 1), 0), 1))
            } else {
                ProgressView(timerInterval: state.startedAt...max(state.endsAt, state.startedAt), countsDown: false) {
                    EmptyView()
                } currentValueLabel: {
                    EmptyView()
                }
            }
        }
        .tint(Theme.honey)
    }
}
