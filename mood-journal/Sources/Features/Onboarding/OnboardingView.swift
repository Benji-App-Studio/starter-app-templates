import SwiftUI

/// Runs the onboarding pages one after another and finishes by handing over to the paywall.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = OnboardingStep.welcome
    /// Which swipe card is on top, for the dots.
    @State private var cardIndex = 0

    var body: some View {
        ZStack {
            page
                .id(step)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .environment(\.onboardingDot, step.dot)
        }
        .frame(maxHeight: .infinity)
        .paperBackground()
        .animation(Motion.respecting(reduceMotion, Motion.step), value: step)
        .sensoryFeedback(.selection, trigger: step)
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
}
