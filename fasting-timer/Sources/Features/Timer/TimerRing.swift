import SwiftUI

/// The ring for the running fast (the arc is the share of the goal so far) or, when nothing runs,
/// the empty ring with the plan in its centre.
struct TimerRing: View {
    let active: Fast?
    let plan: FastingProtocol
    let now: Date

    var body: some View {
        let progress = active?.progress(at: now) ?? 0
        let reached = active?.isGoalReached(at: now) ?? false
        FastingRing(tickCount: active?.goalHours ?? plan.fastHours, arcLength: progress, reached: reached) {
            if let active {
                RunningCenter(fast: active, now: now)
            } else {
                ReadyCenter(plan: plan)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(active == nil ? "Ready to fast" : "Fast in progress")
        .accessibilityValue(accessibilityValue)
    }

    /// One reading per minute instead of the per-second clock, so VoiceOver is not flooded.
    private var accessibilityValue: String {
        guard let active else {
            return "\(plan.id) plan, \(plan.fastHours) hours fasting, \(plan.eatHours) eating"
        }
        let elapsed = active.duration(at: now)
        if active.isGoalReached(at: now) {
            return "Goal reached. \(FastFormat.duration(elapsed)) so far, \(FastFormat.duration(elapsed - active.goalInterval)) past \(active.goalHours) hours"
        }
        return "Hour \(Int(elapsed / 3600) + 1). \(FastFormat.duration(elapsed)) so far, \(FastFormat.duration(active.goalInterval - elapsed)) to go"
    }
}
