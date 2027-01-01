import SwiftUI

/// Gives Dot the time to move by. With Reduce Motion it stands still at zero.
struct DotClock<Content: View>: View {
    @ViewBuilder let content: (TimeInterval) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 20, paused: reduceMotion)) { timeline in
            content(reduceMotion ? 0 : timeline.date.timeIntervalSince(start) + 0.3)
        }
    }
}
