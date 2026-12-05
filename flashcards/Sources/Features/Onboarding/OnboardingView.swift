import SwiftUI

/// One screen for the whole flow. The header stays; only the step in between changes, fading out
/// while the next one rises in. Steps call `next` when they are done.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: OnboardStep = .splash

    private var steps: [OnboardStep] { OnboardStep.flow(goal: model.answer("goal")) }
    private var index: Int { steps.firstIndex(of: step) ?? 0 }
    private var progress: Double { Double(index) / Double(max(steps.count - 1, 1)) }

    var body: some View {
        VStack(spacing: 0) {
            if step.showsHeader {
                OnboardingHeader(progress: progress, onBack: back)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .transition(.opacity)
            }
            ZStack {
                content
                    .id(step)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.background)
        .haptic(.impact(weight: .light), trigger: step)
    }

    @ViewBuilder private var content: some View {
        switch step {
        case .splash: SplashStep(next: next)
        case .welcome: WelcomeStep(next: next)
        case .goal:
            ChoiceStep(id: "goal", title: "What brings you here?", message: "We'll suggest decks that fit.",
                       options: OnboardingConfig.goals, next: next)
        case .languages: LanguagesStep(next: next)
        case .level:
            ChoiceStep(id: "level", title: "What's your level?", message: "So the first cards aren't too easy or too hard.",
                       options: OnboardingConfig.levels, next: next)
        case .focus:
            ChoiceStep(id: "focus", title: "What do you want to focus on?", message: "You can mix both any time.",
                       options: OnboardingConfig.focus, next: next)
        case .help: HelpStep(next: next)
        case .makeCard: MakeCardStep(next: next)
        case .starterDeck: StarterDeckStep(next: next)
        case .stat: StatStep(next: next)
        case .habitsIntro: HabitsIntroStep(next: next)
        case .habit(let number): HabitStep(question: OnboardingConfig.habits[number], number: number, next: next)
        case .curve: CurveStep(next: next)
        case .science: ScienceStep(next: next)
        case .privacy: PrivacyStep(next: next)
        case .notify: NotifyStep(next: next)
        case .loader: LoaderStep { model.onboardingDone = true }
        }
    }

    private func next() {
        let flow = steps
        guard let current = flow.firstIndex(of: step), current + 1 < flow.count else {
            model.onboardingDone = true
            return
        }
        withAnimation(Motion.step) { step = flow[current + 1] }
    }

    private func back() {
        let flow = steps
        guard let current = flow.firstIndex(of: step), current > 1 else { return }
        withAnimation(Motion.step) { step = flow[current - 1] }
    }
}
