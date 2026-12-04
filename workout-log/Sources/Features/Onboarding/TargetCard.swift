import SwiftUI

/// "Easy to achieve −7 kg · You'll lose 9.3% of your body weight", or the gain or steady version.
struct TargetCard: View {
    let currentKg: Double
    let targetKg: Double
    let units: WeightUnit

    var body: some View {
        let change = OnboardingWeightChange(currentKg: currentKg, targetKg: targetKg)
        let easy = change.share <= OnboardingConfig.targetEasyShare
        let tint = change.isSteady || easy ? Theme.success : Theme.gold
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: change.isSteady ? "equal.circle.fill" : "sparkle")
                .font(Theme.Icon.large)
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                HStack(spacing: Theme.Spacing.xs) {
                    Text(change.isSteady ? OnboardingConfig.targetSteady
                         : easy ? OnboardingConfig.targetEasy : OnboardingConfig.targetHard)
                        .foregroundStyle(Theme.ink)
                    if !change.isSteady {
                        Text(change.signed(units))
                            .foregroundStyle(tint)
                            .contentTransition(.numericText())
                    }
                }
                .font(Theme.Typeface.heading)
                Text(change.isSteady ? OnboardingConfig.targetSteadyDetail
                     : OnboardingConfig.targetDetail(lose: change.isLoss, percent: change.percentText))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Theme.Spacing.md)
        .background(tint.opacity(Theme.Opacity.tint), in: .rect(cornerRadius: Theme.Radius.card))
        .animation(Motion.quick, value: targetKg)
        .accessibilityElement(children: .combine)
    }
}
