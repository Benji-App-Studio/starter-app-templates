import SwiftUI

/// One screen for the whole flow, written like a journal conversation. The header and the button
/// never move. Each answered page folds into one quiet line at the top and the next prompt appears
/// beneath it: the old prompt fades out where it is, then the line fades in and the new prompt
/// rises a few points as it fades in. Nothing is pushed or slid.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var promptVisible = true
    @State private var dialProgress = Mood.okay.progress
    @State private var welcomeMood: Mood?
    @State private var planReady = false

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }

    private var canContinue: Bool {
        switch step.kind {
        case .welcome: true
        case .question(let question): model.answer(question.id) != nil
        case .plan: planReady
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                if index > 0 {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ForEach(steps.prefix(index)) { answered in
                            AnsweredLine(question: line(for: answered).question, answer: line(for: answered).answer)
                                .transition(.opacity)
                        }
                    }
                }
                OnboardingPromptView(
                    step: step,
                    dialProgress: $dialProgress,
                    welcomeMood: $welcomeMood,
                    planReady: $planReady
                )
                .id(step.id)
                .opacity(promptVisible ? 1 : 0)
                .transition(Motion.promptTransition(reduceMotion: reduceMotion))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) {
            OnboardingHeader(
                count: steps.count,
                index: index,
                tint: welcomeMood.map(Theme.mood) ?? Theme.ink,
                onBack: back
            )
            .background { MoodWash(mood: welcomeMood).ignoresSafeArea() }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomActionBar(
                wash: welcomeMood,
                button: PrimaryButton(title: isLast ? "Get started" : "Continue", isEnabled: canContinue, action: advance)
            ) {
                EmptyView()
            }
        }
        .background { MoodWash(mood: welcomeMood).ignoresSafeArea() }
        .sensoryFeedback(.impact(weight: .light), trigger: index)
        .onChange(of: dialProgress) {
            welcomeMood = Mood(progress: dialProgress)
        }
    }

    /// How an answered page reads once it has folded into a line.
    private func line(for answered: OnboardingStep) -> (question: String, answer: String?) {
        switch answered.kind {
        case .welcome:
            if let welcomeMood { ("Right now I feel", welcomeMood.label.lowercased()) } else { (answered.title, nil) }
        case .question(let question):
            (answered.title, question.label(for: model.answer(question.id)))
        case .plan:
            (answered.title, nil)
        }
    }

    private func advance() {
        guard canContinue else { return }
        if isLast {
            model.onboardingDone = true
        } else {
            turn(to: index + 1)
        }
    }

    private func back() {
        guard index > 0 else { return }
        turn(to: index - 1)
    }

    /// Fades the current prompt out in place, then changes the page so the layout shifts only
    /// while nothing is visible there.
    private func turn(to next: Int) {
        withAnimation(Motion.quick) {
            promptVisible = false
        } completion: {
            withAnimation(Motion.step) {
                index = next
                promptVisible = true
            }
        }
    }
}
