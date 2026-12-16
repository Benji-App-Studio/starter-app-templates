import SwiftUI

/// The sleep goal: a centred question, then a ruler with the value in a round bubble.
struct GoalRulerStep: View {
    let step: OnboardingStep
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(spacing: Theme.Spacing.hero) {
            StepHeader(step: step)
            GoalRuler(minutes: $model.goalMinutes)
                .padding(.horizontal, -Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.hero)
        }
        .padding(.top, Theme.Spacing.lg)
    }
}
