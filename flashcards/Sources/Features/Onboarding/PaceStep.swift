import SwiftUI

/// The daily goal, with what it adds up to. Plain arithmetic, not a promise.
struct PaceStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        OnboardingPage(title: "How many cards a day?", message: "Reviews and new cards together. Change it any time.") {
            VStack(spacing: Theme.Spacing.lg) {
                VStack(spacing: 0) {
                    Text("\(model.dailyGoal * 90)")
                        .font(Theme.Typeface.number)
                        .monospacedDigit()
                        .foregroundStyle(Theme.accent)
                        .contentTransition(.numericText(value: Double(model.dailyGoal)))
                    Text("card reviews in three months")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                .accessibilityElement(children: .combine)
                GoalOptions(goal: $model.dailyGoal)
            }
            .animation(Motion.step, value: model.dailyGoal)
        }
    }
}
