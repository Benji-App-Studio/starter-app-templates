import SwiftUI

/// Runs the onboarding pages one after another and finishes by handing over to the paywall.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = OnboardingStep.welcome
    /// Which swipe card is on top, for the dots.
    @State private var cardIndex = 0

    var body: some View {
        VStack(spacing: 0) {
            header
            ZStack {
                page
                    .id(step)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxHeight: .infinity)
        }
        .paperBackground()
        .animation(Motion.respecting(reduceMotion, Motion.step), value: step)
        .sensoryFeedback(.selection, trigger: step)
    }

    private var header: some View {
        HStack {
            if step.rawValue > OnboardingStep.age.rawValue {
                CircleIconButton(symbol: "chevron.left", label: "Back") { back() }
            } else {
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
            Spacer()
            if step == .tests || step.dot != nil {
                ProgressDots(count: OnboardingConfig.dotCount, current: step.dot ?? cardIndex)
            }
            Spacer()
            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
    }

    @ViewBuilder
    private var page: some View {
        switch step {
        case .welcome: WelcomeStep(next: next)
        case .profile: ProfileStep(next: next)
        case .age: AgeStep(next: next)
        case .tests: SwipeTestsStep(index: $cardIndex, next: next)
        case .value: ValueStep(next: next)
        case .notify: NotifyStep(next: next)
        case .guide: TrialGuideStep(next: next)
        case .reminder: TrialReminderStep { model.onboardingDone = true }
        }
    }

    private func next() {
        guard let following = OnboardingStep(rawValue: step.rawValue + 1) else { return }
        step = following
    }

    private func back() {
        guard let previous = OnboardingStep(rawValue: step.rawValue - 1) else { return }
        if previous == .tests {
            cardIndex = 0
            model.likedTests = []
        }
        step = previous
    }
}
