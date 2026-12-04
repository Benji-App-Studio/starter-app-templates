import SwiftUI

/// Nutrition intro two: the manual meal form filled in with a sample meal.
struct MealEntryArt: View {
    var body: some View {
        let macros = OnboardingConfig.sampleMacros
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(OnboardingConfig.addMeal)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .padding(.top, Theme.Spacing.md)
            field(OnboardingConfig.mealNameLabel, OnboardingConfig.sampleMealName)
            field(OnboardingConfig.mealKcalLabel, "\(OnboardingConfig.sampleMealKcal) \(OnboardingConfig.kcalUnit)")
            HStack(spacing: Theme.Spacing.xs) {
                chip(OnboardingConfig.protein, macros.protein, Theme.protein)
                chip(OnboardingConfig.carbs, macros.carbs, Theme.carbs)
                chip(OnboardingConfig.fat, macros.fat, Theme.fat)
            }
            Text(OnboardingConfig.addMeal.uppercased())
                .font(Theme.Typeface.button)
                .foregroundStyle(Theme.onAccent)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.fieldHeight)
                .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.button))
        }
    }

    private func field(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
            Text(label)
                .font(Theme.Typeface.axis)
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.fieldHeight, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.sm)
                .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
        }
    }

    private func chip(_ label: String, _ grams: Int, _ tint: Color) -> some View {
        VStack(spacing: Theme.Spacing.hair) {
            Text("\(grams)\(OnboardingConfig.gramUnit)")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
            Text(label)
                .font(Theme.Typeface.axis)
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.number)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
    }
}
