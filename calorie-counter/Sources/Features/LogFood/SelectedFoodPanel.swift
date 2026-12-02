import SwiftUI

/// A food from the list being logged: its name, the servings stepper and the live totals.
struct SelectedFoodPanel: View {
    let food: Food
    @Binding var servings: Double
    let onChange: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(food.name)
                        .font(Theme.Typeface.section)
                        .foregroundStyle(Theme.ink)
                    HStack(spacing: Theme.Spacing.sm) {
                        Text(food.serving)
                            .font(Theme.Typeface.caption)
                        Text("\(food.calories) kcal")
                            .font(Theme.Typeface.gramsSmall)
                    }
                    .foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                TextLink(title: "Change", underlined: true, action: onChange)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .accessibilityLabel("Choose another food")
            }
            LabelRule(weight: Theme.Rule.heavy)
            ServingStepper(servings: $servings)
            LabelRule(color: Theme.hairline)
            HStack(alignment: .bottom, spacing: Theme.Spacing.sm) {
                TotalCell(value: Int((Double(food.calories) * servings).rounded()).formatted(), name: "kcal", isLarge: true)
                TotalCell(value: grams(food.protein), name: "protein", key: Theme.protein)
                TotalCell(value: grams(food.carbs), name: "carbs", key: Theme.carbs)
                TotalCell(value: grams(food.fat), name: "fat", key: Theme.fat)
            }
            .animation(Motion.quick, value: servings)
            LabelRule(weight: Theme.Rule.medium)
        }
    }

    private func grams(_ perServing: Double) -> String {
        "\(Int((perServing * servings).rounded())) g"
    }
}
