import SwiftUI

/// A meal's heading on the label: the name in heavy type, its calories in the gram face, an add
/// button, and a medium rule under it.
struct MealHeader: View {
    let meal: Meal
    let calories: Int
    let hasLogs: Bool
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(meal.label)
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.sm)
                if hasLogs {
                    Text("\(calories.formatted()) kcal")
                        .font(Theme.Typeface.grams)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText(value: Double(calories)))
                        .lineLimit(1)
                }
                IconButton(title: "Add to \(meal.label.lowercased())", systemImage: "plus", action: onAdd)
            }
            LabelRule(weight: Theme.Rule.medium)
        }
    }
}
