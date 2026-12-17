import SwiftUI

/// The bronze art square on a plan row. Cut-out objects sit inside the plinth; full scenes fill
/// it. Locked steps get a small padlock on the corner.
struct PlanThumb: View {
    let step: PlanStep
    let isLocked: Bool
    var isDone = false

    var body: some View {
        Theme.stage
            .overlay {
                if step.artIsCutout {
                    Image(decorative: step.art)
                        .resizable()
                        .scaledToFit()
                        .padding(Theme.Spacing.xs)
                } else {
                    Image(decorative: step.art)
                        .resizable()
                        .scaledToFill()
                }
            }
            .frame(width: Theme.Size.planThumb, height: Theme.Size.planThumb)
            .clipShape(.rect(cornerRadius: Theme.Radius.row))
            .saturation(isLocked ? 0.2 : 1)
            .overlay(alignment: .bottomTrailing) {
                if isLocked || isDone {
                    Image(systemName: isDone ? "checkmark" : "lock.fill")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(isDone ? Theme.onPositive : Theme.onStage)
                        .frame(width: Theme.Spacing.lg + 2, height: Theme.Spacing.lg + 2)
                        .background(isDone ? Theme.positive : Theme.stage, in: .circle)
                        .overlay { Circle().stroke(Theme.surface, lineWidth: 2) }
                        .offset(x: Theme.Spacing.xxs, y: Theme.Spacing.xxs)
                }
            }
            .accessibilityHidden(true)
    }
}
