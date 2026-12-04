import SwiftUI

/// Workout plan: session length, days a week and the equipment place, beside a full-body figure.
struct WorkoutPlanCard: View {
    let profile: Profile

    var body: some View {
        let place = OnboardingConfig.location.options.first { $0.id == profile.location }?.label ?? profile.location
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(OnboardingConfig.workoutTitle)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    PlanFactRow(symbol: "clock", title: OnboardingConfig.durationLabel,
                                value: OnboardingConfig.minutes(profile.durationMinutes))
                    PlanFactRow(symbol: "calendar", title: OnboardingConfig.frequencyLabel,
                                value: OnboardingConfig.daysPerWeek(profile.daysPerWeek))
                    PlanFactRow(symbol: "dumbbell", title: OnboardingConfig.equipmentLabel, value: place)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                BodyMap(height: Theme.Size.planFigure, showsBack: false) { _ in Theme.accent }
                    .accessibilityHidden(true)
            }
        }
        .padding(Theme.Spacing.md)
        .cardBackground(radius: Theme.Radius.hero)
    }
}
