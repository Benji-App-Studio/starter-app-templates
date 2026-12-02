import SwiftUI

/// A meal's heading on the label: the name in heavy type, its calories in the gram face, an add
/// button once something is logged, and a medium rule under it.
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
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .layoutPriority(1)
                Spacer(minLength: Theme.Spacing.sm)
                if hasLogs {
                    Text("\(calories.formatted()) kcal")
                        .font(Theme.Typeface.grams)
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText(value: Double(calories)))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                // An empty meal's own row is the add button, so the header only offers one once
                // something is logged.
                if hasLogs {
                    IconButton(title: "Add to \(meal.label.lowercased())", systemImage: "plus", action: onAdd)
                }
            }
            .frame(minHeight: Theme.Size.tapTarget)
            LabelRule(weight: Theme.Rule.medium)
        }
    }
}
