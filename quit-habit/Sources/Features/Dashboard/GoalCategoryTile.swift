import SwiftUI

struct GoalCategoryTile: View {
    let category: GoalCategory
    let reached: Int

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            IconWell(symbol: category.symbol, tint: category.tint)
            VStack(spacing: 0) {
                Text(category.title)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.label)
                Text("\(reached) of \(category.goals.count)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
            ProgressBar(value: Double(reached) / Double(max(1, category.goals.count)), tint: category.tint)
        }
        .card(padding: Theme.Spacing.sm, fillsHeight: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(category.title)
        .accessibilityValue("\(reached) of \(category.goals.count) goals")
        .accessibilityAddTraits(.isButton)
    }
}
