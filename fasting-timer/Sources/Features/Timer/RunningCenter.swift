import SwiftUI

/// Inside the ring while a fast runs: the hour, the clock, and what is left (or how far past).
/// Phase labels are by time only; the app makes no claims about the body.
struct RunningCenter: View {
    let fast: Fast
    let now: Date

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let elapsed = fast.duration(at: now)
        let reached = fast.isGoalReached(at: now)
        VStack(spacing: Theme.Spacing.xs) {
            Text(reached ? "Goal reached" : "Hour \(Int(elapsed / 3600) + 1)")
                .font(Theme.Typeface.label)
                .foregroundStyle(reached ? Theme.gold : Theme.muted)
                .contentTransition(.opacity)
            Text(FastFormat.clock(elapsed))
                .font(Theme.Typeface.timer)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(reduceMotion ? .opacity : .numericText(value: elapsed))
                .animation(Motion.tick, value: Int(elapsed))
                .accessibilityLabel(FastFormat.duration(elapsed))
            Text(reached
                 ? "\(FastFormat.duration(elapsed - fast.goalInterval)) past \(fast.goalHours) hours"
                 : "\(FastFormat.duration(fast.goalInterval - elapsed)) to go")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
