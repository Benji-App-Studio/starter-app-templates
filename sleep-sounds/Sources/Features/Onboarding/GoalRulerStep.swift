import SwiftUI

/// The sleep goal: a bubble with the hours over a ruler to drag.
struct GoalRulerStep: View {
    let step: OnboardingStep
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            StepHeader(step: step)
            VStack(spacing: Theme.Spacing.lg) {
                Text(NightFormat.goal(model.goalMinutes))
                    .font(Theme.Typeface.hero.monospacedDigit())
                    .foregroundStyle(Theme.skyTop)
                    .contentTransition(.numericText())
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.onSky, in: .capsule)
                    .animation(Motion.quick, value: model.goalMinutes)
                    .accessibilityHidden(true)
                GoalRuler(minutes: $model.goalMinutes)
                    .padding(.horizontal, -Theme.Spacing.gutter)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
