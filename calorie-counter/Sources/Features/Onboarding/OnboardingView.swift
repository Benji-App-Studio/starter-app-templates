import SwiftUI

/// Runs the quiz. Each step is a view chosen by its kind; answers write straight into `AppModel`,
/// so the quiz resumes where it stopped. When the last step finishes, the funnel moves to the paywall.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var feedback: QuizFeedback?
    @State private var showsFeedback = false

    private var index: Int { min(max(model.quizIndex, 0), QuizSteps.all.count - 1) }

    private var context: QuizContext {
        @Bindable var model = model
        let canGoBack = QuizNavigator.previous(before: index, answers: model.answers) != nil
        let back: (() -> Void)? = canGoBack ? { goBack() } : nil
        return QuizContext(
            step: QuizSteps.all[index],
            progress: QuizNavigator.progress(at: index, answers: model.answers),
            answers: $model.answers,
            next: { advance() },
            back: back
        )
    }

    var body: some View {
        let step = QuizSteps.all[index]
        ZStack {
            QuizStepView(context: context)
                .id(step.id)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .animation(Motion.step, value: index)
        .sensoryFeedback(.selection, trigger: index)
        .sheet(isPresented: $showsFeedback) {
            if let feedback {
                FeedbackSheet(feedback: feedback, section: step.section ?? .profile, answers: model.answers) {
                    showsFeedback = false
                    moveOn()
                }
            }
        }
    }

    private func advance() {
        let step = QuizSteps.all[index]
        if let feedback = step.feedback, feedback.when(model.answers) {
            self.feedback = feedback
            showsFeedback = true
        } else {
            moveOn()
        }
    }

    private func moveOn() {
        if let next = QuizNavigator.next(after: index, answers: model.answers) {
            model.quizIndex = next
        } else {
            model.funnel = .paywall
        }
    }

    private func goBack() {
        if let previous = QuizNavigator.previous(before: index, answers: model.answers) {
            model.quizIndex = previous
        }
    }
}
