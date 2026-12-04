import SwiftUI

struct GoalCategoryTile: View {
    let category: GoalCategory
    let reached: Int

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: category.symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(category.tint)
            Text(category.title)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.label)
            ProgressBar(value: Double(reached) / Double(max(1, category.goals.count)), tint: category.tint)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(category.title)
        .accessibilityValue("\(reached) of \(category.goals.count) goals")
        .accessibilityAddTraits(.isButton)
    }
}
