import SwiftUI

struct NextGoalCard: View {
    let goal: Goal
    let progress: Double
    let currencyCode: String

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: goal.category.symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(goal.category.tint)
                .frame(width: Theme.Size.goalIcon, height: Theme.Size.goalIcon)
                .background(goal.category.tint.opacity(0.16), in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Next goal")
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.secondary)
                Text(goal.title(currencyCode: currencyCode))
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                ProgressBar(value: progress, tint: goal.category.tint)
            }
        }
        .card()
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(Int(progress * 100)) percent")
    }
}
