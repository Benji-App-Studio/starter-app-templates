import SwiftUI

/// One dot per planned session; filled dots are finished. Sessions beyond the goal add a short bar.
struct GoalDots: View {
    let goal: Int
    let done: Int
    var size = Theme.Size.goalDot
    var tint = Theme.accent

    var body: some View {
        HStack(spacing: size * 0.8) {
            ForEach(0..<goal, id: \.self) { index in
                Circle()
                    .fill(index < done ? tint : Theme.hairline)
                    .frame(width: size, height: size)
            }
            if done > goal {
                Capsule()
                    .fill(tint)
                    .frame(width: size * 2, height: size)
            }
        }
        .animation(Motion.quick, value: done)
        .animation(Motion.quick, value: goal)
        .accessibilityElement()
        .accessibilityLabel("\(min(done, goal)) of \(goal) sessions")
    }
}
