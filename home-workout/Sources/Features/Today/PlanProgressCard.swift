import SwiftUI

/// The plan's bar on Today: workouts done out of the plan's total.
struct PlanProgressCard: View {
    let trainer: Trainer

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text(trainer.plan.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(min(trainer.planSessionsDone, trainer.planSessionsTotal)) of \(trainer.planSessionsTotal)")
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.numericText())
            }
            ProgressBar(value: trainer.planProgress)
            Text(trainer.plan.summary)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
