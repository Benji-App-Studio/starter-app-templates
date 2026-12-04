import SwiftUI

/// The big ring. Running: the stage, the time left (or past the goal) and the elapsed time.
/// Ready: the plan's hours. The arc turns green once the goal is reached.
struct FastDial: View {
    let fast: Fast?
    let plan: FastingProtocol
    let now: Date

    var body: some View {
        let goalHours = fast?.goalHours ?? plan.fastHours
        let progress = fast?.progress(at: now) ?? 0
        let reached = fast?.isGoalReached(at: now) ?? false
        StageRing(progress: progress, goalHours: goalHours, reached: reached) {
            VStack(spacing: Theme.Spacing.xxs) {
                if let fast {
                    let elapsed = fast.duration(at: now)
                    Text(FastStage.stage(atHours: elapsed / 3600).title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(reached ? Theme.success : Theme.accent)
                    Text(reached ? "PAST GOAL" : "REMAINING")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.muted)
                    Text(FastFormat.clock(abs(fast.goalInterval - elapsed)))
                        .font(Theme.Typeface.timer.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                        .animation(Motion.tick, value: Int(elapsed))
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                    Text("Fasting for \(FastFormat.duration(elapsed))")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                } else {
                    Text("Ready to fast")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.muted)
                    Text("\(plan.fastHours)h")
                        .font(Theme.Typeface.bigNumber)
                        .foregroundStyle(Theme.ink)
                    Text("\(plan.eatHours)h eating window")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .multilineTextAlignment(.center)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .animation(Motion.value, value: progress)
        .padding(.vertical, Theme.Spacing.md)
        .accessibilityElement(children: .combine)
    }
}
