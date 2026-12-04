import SwiftUI

/// The top of the plan page: "Your plan is ready", then how much could change and by when, or the
/// goal itself when the target weight is the current weight.
struct PlanHeadline: View {
    let profile: Profile
    let units: WeightUnit

    var body: some View {
        let change = OnboardingWeightChange(currentKg: profile.weightKg, targetKg: profile.targetKg)
        VStack(spacing: Theme.Spacing.sm) {
            Mascot(pose: .cheer, size: Theme.Size.mascotMedium, breathes: true)
            Text(OnboardingConfig.planLead)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.muted)
            Text(OnboardingConfig.planTitle)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.xxs) {
                if change.isSteady {
                    Text(OnboardingConfig.planSteadyGoal)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                    Text(OnboardingConfig.planSteady(profile.goal))
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.accent)
                } else {
                    Text(OnboardingConfig.planGoal(lose: change.isLoss))
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                    Text("\(change.amount(units)) \(OnboardingConfig.byDate) \(NutritionMath.goalDate(profile).formatted(.dateTime.month(.wide).day()))")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.accent)
                }
            }
            .multilineTextAlignment(.center)
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .cardBackground(radius: Theme.Radius.hero, fill: Theme.accentTint)
        }
        .accessibilityElement(children: .combine)
    }
}
