import SwiftUI

/// Onboarding: intro carousel, units, the first sip, smart reminders, the goal quiz and the plan
/// loader. Then `onboardingDone` flips and the root view shows the paywall.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: OnboardingStep = .intro

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Group {
                switch step {
                case .intro: IntroStepView(onNext: advance)
                case .units: UnitsStepView(onNext: advance)
                case .firstSip: FirstSipStepView(onNext: advance)
                case .reminders: RemindersStepView(onNext: advance)
                case .goal: GoalQuizView(onFinish: advance)
                case .loader: PlanLoaderView { model.onboardingDone = true }
                }
            }
            .id(step)
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if step.skippable {
                TextAction(title: "SKIP", color: Theme.quiet, action: advance)
                    .padding(.trailing, Theme.Spacing.xs)
                    .transition(.opacity)
            }
        }
        .background(Theme.background)
        .haptic(.impact(weight: .light), trigger: step, enabled: settings.haptics)
    }

    private func advance() {
        if let next = step.next { go(next) }
    }

    private func go(_ target: OnboardingStep) {
        withAnimation(Motion.screen) { step = target }
    }
}
