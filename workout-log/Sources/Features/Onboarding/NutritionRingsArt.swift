import SwiftUI

/// Nutrition intro three: today's calorie ring and the three macro rings, filled with the
/// person's own targets so the page shows their numbers.
struct NutritionRingsArt: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let profile = model.profile
        let macros = NutritionMath.macros(profile)
        let fill = OnboardingConfig.sampleMacroFill
        VStack(spacing: Theme.Spacing.md) {
            Text(OnboardingConfig.today)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .padding(.top, Theme.Spacing.md)
            ProgressRing(value: OnboardingConfig.sampleRingFill, tint: Theme.accent, lineWidth: Theme.Size.ringStrokeSmall) {
                VStack(spacing: 0) {
                    Text(NutritionMath.dailyCalories(profile), format: .number)
                        .font(Theme.Typeface.numeralSmall)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.number)
                    Text(OnboardingConfig.kcalUnit)
                        .font(Theme.Typeface.axis)
                        .foregroundStyle(Theme.muted)
                }
                .padding(Theme.Spacing.xs)
            }
            .frame(width: Theme.Size.tourRing, height: Theme.Size.tourRing)
            HStack(spacing: Theme.Spacing.xs) {
                macro(OnboardingConfig.protein, macros.protein, fill.protein, Theme.protein)
                macro(OnboardingConfig.carbs, macros.carbs, fill.carbs, Theme.carbs)
                macro(OnboardingConfig.fat, macros.fat, fill.fat, Theme.fat)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func macro(_ title: String, _ grams: Int, _ value: Double, _ tint: Color) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            ProgressRing(value: value, tint: tint, lineWidth: Theme.Size.ringStrokeSmall / 2)
                .frame(width: Theme.Size.optionIcon, height: Theme.Size.optionIcon)
            Text("\(grams)\(OnboardingConfig.gramUnit)")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
            Text(title)
                .font(Theme.Typeface.axis)
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.number)
        }
        .frame(maxWidth: .infinity)
    }
}
