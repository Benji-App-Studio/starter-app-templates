import SwiftUI

/// Fifteen steps on a pink wash: a back chevron on every step, a five-part bar and Skip on the quiz,
/// and one pinned pill button. The last step finishes onboarding; RootView moves on.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var picks: [String: Set<String>] = [:]

    private var steps: [OnboardingStep] { OnboardingConfig.steps }
    private var step: OnboardingStep { steps[index] }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                canGoBack: index > 0,
                quizProgress: quizProgress,
                back: { move(-1) },
                skip: step.isQuiz ? { move(1) } : nil
            )
            Group {
                switch step {
                case .welcome:
                    WelcomeStep()
                case .feature(let slide):
                    FeatureStep(slide: slide)
                case .question(let question):
                    QuestionStep(question: question, selection: selection(question))
                case .graph:
                    GraphStep()
                case .confirm(let title, let image):
                    ConfirmStep(title: title, image: image)
                case .promise:
                    PromiseStep()
                }
            }
            .id(index)
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .animation(Motion.step, value: index)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: ctaTitle, isEnabled: canContinue) { advance() }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
        }
        .background {
            LinearGradient(colors: [Theme.wash, Theme.background], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        }
        .sensoryFeedback(.selection, trigger: index)
    }

    /// Which of the five quiz steps this is (1…5), or nil outside the quiz.
    private var quizProgress: Int? {
        guard step.isQuiz else { return nil }
        return steps[...index].filter(\.isQuiz).count
    }

    private var ctaTitle: String {
        switch step {
        case .welcome: OnboardingConfig.welcomeCTA
        case .confirm: "Yes, I do"
        case .promise: "Yes, I promise"
        default: "Continue"
        }
    }

    private var canContinue: Bool {
        if case .question(let question) = step { return !(picks[question.id] ?? []).isEmpty }
        return true
    }

    private func selection(_ question: OnboardingQuestion) -> Binding<Set<String>> {
        $picks[question.id].withDefault([])
    }

    private func advance() {
        if case .question(let question) = step {
            model.answers[question.id] = question.options.filter { (picks[question.id] ?? []).contains($0) }.joined(separator: "|")
        }
        if index == steps.count - 1 {
            model.onboardingDone = true
        } else {
            move(1)
        }
    }

    private func move(_ delta: Int) {
        index = min(max(index + delta, 0), steps.count - 1)
    }
}
