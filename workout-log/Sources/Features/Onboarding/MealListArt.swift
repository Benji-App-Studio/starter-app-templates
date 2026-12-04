import SwiftUI

/// Nutrition intro one: today's meals as a short list with their calories.
struct MealListArt: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(OnboardingConfig.todayMeals)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .padding(.top, Theme.Spacing.md)
            ForEach(OnboardingConfig.sampleMeals, id: \.name) { meal in
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text(meal.slot)
                        .font(Theme.Typeface.axis)
                        .foregroundStyle(Theme.muted)
                    HStack {
                        Text(meal.name)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                        Spacer(minLength: Theme.Spacing.xxs)
                        Text("\(meal.kcal) \(OnboardingConfig.kcalUnit)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.accent)
                    }
                }
                .padding(Theme.Spacing.sm)
                .cardBackground(radius: Theme.Radius.table)
            }
            Label(OnboardingConfig.addMeal, systemImage: "plus")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.accent)
                .padding(.top, Theme.Spacing.xxs)
        }
    }
}
