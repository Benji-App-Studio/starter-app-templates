import SwiftUI

/// Tour page four: a nutrition ring card and a logged-sets card, side by side.
struct AllInOneArt: View {
    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            VStack(spacing: Theme.Spacing.sm) {
                ProgressRing(value: OnboardingConfig.sampleRingFill, tint: Theme.accent, lineWidth: Theme.Size.ringStrokeSmall) {
                    VStack(spacing: 0) {
                        Text(OnboardingConfig.sampleKcalLeft, format: .number)
                            .font(Theme.Typeface.numeralSmall)
                            .foregroundStyle(Theme.ink)
                        Text(OnboardingConfig.kcalLeft)
                            .font(Theme.Typeface.axis)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .frame(width: Theme.Size.tourRing, height: Theme.Size.tourRing)
                HStack(spacing: Theme.Spacing.xs) {
                    macro(Theme.protein, OnboardingConfig.sampleMacroFill.protein)
                    macro(Theme.carbs, OnboardingConfig.sampleMacroFill.carbs)
                    macro(Theme.fat, OnboardingConfig.sampleMacroFill.fat)
                }
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .cardBackground(radius: Theme.Radius.hero)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(OnboardingConfig.sampleExercise)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                ForEach(1...OnboardingConfig.sampleSetCount, id: \.self) { set in
                    HStack {
                        Text("\(set)")
                            .foregroundStyle(Theme.muted)
                        Spacer()
                        Text(OnboardingConfig.sampleSet)
                            .foregroundStyle(Theme.ink)
                        Image(systemName: "checkmark")
                            .font(Theme.Icon.cell)
                            .foregroundStyle(Theme.success)
                    }
                    .font(Theme.Typeface.label)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .frame(minHeight: Theme.Size.iconCell)
                    .background(Theme.successTint, in: .rect(cornerRadius: Theme.Radius.small))
                }
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .cardBackground(radius: Theme.Radius.hero)
        }
        .accessibilityHidden(true)
    }

    private func macro(_ tint: Color, _ value: Double) -> some View {
        ProgressRing(value: value, tint: tint, lineWidth: Theme.Size.ringStrokeSmall / 2)
            .frame(width: Theme.Size.iconCell, height: Theme.Size.iconCell)
    }
}
