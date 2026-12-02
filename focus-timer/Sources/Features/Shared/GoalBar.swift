import SwiftUI

/// A thin bar filling toward the daily goal, one step per finished session. Full, it turns to the
/// break green; the text next to it says "Goal met", so the colour is never the only sign.
/// Decorative for VoiceOver: that text carries the numbers.
struct GoalBar: View {
    /// Sessions finished that day.
    let done: Int
    /// Sessions in the daily goal.
    let goal: Int
    var tint = Theme.secondary
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var fraction: Double { goal > 0 ? min(1, Double(done) / Double(goal)) : 0 }
    private var isMet: Bool { goal > 0 && done >= goal }

    var body: some View {
        Capsule()
            .fill(Theme.hairline)
            .overlay {
                GoalFill(fraction: fraction)
                    .fill(isMet ? Theme.breakTone : tint)
            }
            .frame(height: Theme.Size.goalBar)
            .animation(reduceMotion ? nil : Motion.quick, value: fraction)
            .accessibilityHidden(true)
    }
}
