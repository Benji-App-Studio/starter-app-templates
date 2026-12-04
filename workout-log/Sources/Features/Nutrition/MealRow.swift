import SwiftUI

/// A logged meal: the slot's glyph, the name, its calories and the three macros in their colours.
/// Tapping it opens the meal to edit.
struct MealRow: View {
    let meal: Meal

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: meal.mealSlot.symbol)
                .font(Theme.Icon.large)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.accentTint, in: .rect(cornerRadius: Theme.Radius.table))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(meal.name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                HStack(spacing: Theme.Spacing.sm) {
                    macro(meal.proteinG, "P", Theme.protein)
                    macro(meal.carbsG, "C", Theme.carbs)
                    macro(meal.fatG, "F", Theme.fat)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: Theme.Spacing.hair) {
                Text(meal.kcal, format: .number)
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.ink)
                Text("kcal")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(Theme.Spacing.sm)
        .cardBackground()
        .contentShape(.rect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(meal.name), \(meal.kcal) calories, protein \(grams(meal.proteinG)), carbs \(grams(meal.carbsG)), fat \(grams(meal.fatG))")
    }

    private func macro(_ value: Double, _ letter: String, _ tint: Color) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Text(letter)
                .font(Theme.Typeface.badge)
                .foregroundStyle(tint)
            Text(grams(value))
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
    }

    private func grams(_ value: Double) -> String {
        "\(value.formatted(.number.precision(.fractionLength(0...1)))) g"
    }
}
