import SwiftUI

/// Step goal plus optional calorie and distance goals.
struct GoalsSheet: View {
    @Environment(Profile.self) private var profile
    @Environment(\.dismiss) private var dismiss

    private var distanceInUnits: Double {
        Measurement(value: profile.distanceGoalKm, unit: UnitLength.kilometers).converted(to: profile.units.distanceUnit).value
    }

    var body: some View {
        @Bindable var profile = profile
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        Label("Daily steps", systemImage: MetricKind.steps.symbol)
                            .font(Theme.Typeface.headline)
                        ValueStepper(value: profile.stepGoal.formatted(), unit: "steps a day",
                                     canDecrease: profile.stepGoal > Profile.Defaults.stepGoalRange.lowerBound,
                                     canIncrease: profile.stepGoal < Profile.Defaults.stepGoalRange.upperBound,
                                     decrease: { change(\.stepGoal, by: -Profile.Defaults.stepGoalStep) },
                                     increase: { change(\.stepGoal, by: Profile.Defaults.stepGoalStep) })
                    }
                    .card()

                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        Toggle(isOn: $profile.calorieGoalOn.animation(Motion.step)) {
                            Label("Calories", systemImage: MetricKind.calories.symbol)
                                .font(Theme.Typeface.headline)
                        }
                        if profile.calorieGoalOn {
                            ValueStepper(value: profile.calorieGoal.formatted(), unit: "active kcal a day",
                                         canDecrease: profile.calorieGoal > 50, canIncrease: profile.calorieGoal < 2_000,
                                         decrease: { change(\.calorieGoal, by: -25) },
                                         increase: { change(\.calorieGoal, by: 25) })
                        }
                    }
                    .card()

                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        Toggle(isOn: $profile.distanceGoalOn.animation(Motion.step)) {
                            Label("Distance", systemImage: MetricKind.distance.symbol)
                                .font(Theme.Typeface.headline)
                        }
                        if profile.distanceGoalOn {
                            ValueStepper(value: distanceInUnits.formatted(.number.precision(.fractionLength(1))),
                                         unit: "\(profile.units.distanceSymbol) a day",
                                         canDecrease: profile.distanceGoalKm > 1, canIncrease: profile.distanceGoalKm < 40,
                                         decrease: { stepDistance(-0.5) }, increase: { stepDistance(0.5) })
                        }
                    }
                    .card()
                }
                .tint(Theme.accent)
                .foregroundStyle(Theme.ink)
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle("Goals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sensoryFeedback(.selection, trigger: profile.stepGoal)
            .sensoryFeedback(.selection, trigger: profile.calorieGoal)
            .sensoryFeedback(.selection, trigger: profile.distanceGoalKm)
        }
    }

    private func change(_ keyPath: ReferenceWritableKeyPath<Profile, Int>, by delta: Int) {
        withAnimation(Motion.quick) { profile[keyPath: keyPath] += delta }
    }

    /// Steps of half a kilometer or half a mile.
    private func stepDistance(_ delta: Double) {
        let unitKm = profile.units == .metric ? 1 : 1.609_34
        withAnimation(Motion.quick) {
            profile.distanceGoalKm = min(40, max(1, profile.distanceGoalKm + delta * unitKm))
        }
    }
}
