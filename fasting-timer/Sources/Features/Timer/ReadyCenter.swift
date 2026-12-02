import SwiftUI

/// Inside the empty ring: the plan a fast would start on.
struct ReadyCenter: View {
    let plan: FastingProtocol

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text("Ready")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.muted)
            Text(plan.id)
                .font(Theme.Typeface.timer)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.opacity)
            Text("\(plan.fastHours) hours fasting, \(plan.eatHours) eating")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .animation(Motion.step, value: plan)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
