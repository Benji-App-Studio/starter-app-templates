import SwiftUI

/// Daily recommendation: calories, protein, carbs and fat worked out from the answers.
struct DailyRecommendationCard: View {
    let profile: Profile

    var body: some View {
        let macros = NutritionMath.macros(profile)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text(OnboardingConfig.dailyTitle)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text(OnboardingConfig.dailyDetail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.xs) { rings(macros) }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.md) {
                    rings(macros)
                }
            }
        }
        .padding(Theme.Spacing.md)
        .cardBackground(radius: Theme.Radius.hero)
    }

    @ViewBuilder private func rings(_ macros: (protein: Int, carbs: Int, fat: Int)) -> some View {
        MacroRing(title: OnboardingConfig.calories, value: NutritionMath.dailyCalories(profile),
                  unit: OnboardingConfig.kcalUnit, tint: Theme.accent)
        MacroRing(title: OnboardingConfig.protein, value: macros.protein, unit: OnboardingConfig.gramUnit, tint: Theme.protein)
        MacroRing(title: OnboardingConfig.carbs, value: macros.carbs, unit: OnboardingConfig.gramUnit, tint: Theme.carbs)
        MacroRing(title: OnboardingConfig.fat, value: macros.fat, unit: OnboardingConfig.gramUnit, tint: Theme.fat)
    }
}
