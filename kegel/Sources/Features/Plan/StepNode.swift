import SwiftUI

/// The circle on the plan's timeline: empty, ticked green, or locked.
struct StepNode: View {
    let isDone: Bool
    let isLocked: Bool
    let isNext: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(isDone ? Theme.positive : Theme.well)
            Circle()
                .strokeBorder(isNext && !isDone ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
            if isDone || isLocked {
                Image(systemName: isDone ? "checkmark" : "lock.fill")
                    .font(Theme.Typeface.callout.weight(.bold))
                    .foregroundStyle(isDone ? Theme.onPositive : Theme.faint)
                    .contentTransition(.symbolEffect(.replace))
            }
        }
        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
        .motion(Motion.quick, value: isDone)
        .accessibilityHidden(true)
    }
}
