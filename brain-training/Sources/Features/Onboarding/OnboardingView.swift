import SwiftUI

/// Eight steps, in the reference's order: welcome, main goal, what to uncover, areas to improve,
/// gender, age, daily goal, how you found the app. Finishing opens the paywall pages.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0

    private let steps = OnboardingConfig.steps

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            if index == 0 {
                WelcomeStep { index = 1 }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else {
                VStack(spacing: Theme.Spacing.xs) {
                    OnboardingProgress(current: index - 1, total: steps.count) { index -= 1 }
                    QuestionStep(step: steps[index - 1], onNext: next)
                        .id(index)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
        }
        .motion(Motion.screen, value: index)
    }

    private func next() {
        if index < steps.count {
            index += 1
        } else {
            model.onboardingDone = true
        }
    }
}
