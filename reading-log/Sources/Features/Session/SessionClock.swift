import SwiftUI

/// The big session clock. The digits roll once a second while it runs and dim while it is paused.
struct SessionClock: View {
    let session: ActiveSession
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let seconds = Int(session.elapsed(at: timeline.date))
            Text(ReadingFormat.clock(seconds))
                .font(Theme.Typeface.timer)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .animation(Motion.animation(Motion.tick, reduceMotion: reduceMotion), value: seconds)
                .accessibilityLabel("Reading time")
                .accessibilityValue(ReadingFormat.full(seconds))
        }
        .opacity(session.isRunning ? 1 : 0.5)
        .animation(Motion.quick, value: session.isRunning)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
}
