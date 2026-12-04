import SwiftUI

/// Onboarding: intro carousel, units, the first sip, smart reminders, the goal quiz and the plan
/// loader. Then `onboardingDone` flips and the root view shows the paywall.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: OnboardingStep = .intro

    var body: some View {
        ZStack(alignment: .topLeading) {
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

            if let previous = step.previous, step != .loader {
                Button { go(previous) } label: {
                    Image(systemName: "chevron.left")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(step == .goal ? Theme.onQuiz : Theme.secondary)
                        .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Back")
                .padding(.leading, Theme.Spacing.xs)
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
