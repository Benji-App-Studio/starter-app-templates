import SwiftUI

/// The words and answers of the current quiz page. The table above stays the same one.
struct QuizContent: View {
    let step: QuizStep
    @Binding var isTyping: Bool
    let isForward: Bool
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        @Bindable var model = model
        ZStack {
            Group {
                switch step.kind {
                case .welcome: WelcomePage(onStart: onNext)
                case .name: NamePage(answers: $model.answers, isTyping: $isTyping, onNext: onNext)
                case .body: BodyPage(answers: $model.answers, isTyping: $isTyping, onNext: onNext)
                case .target: TargetPage(answers: $model.answers, isTyping: $isTyping, onNext: onNext)
                case .plan: PlanPage(answers: model.answers, target: model.suggestedTarget, isChange: model.isChangingAnswers, onNext: onNext)
                case .question:
                    if let question = QuizSteps.question(step, answers: model.answers) {
                        QuestionPage(id: step.id, question: question, answers: $model.answers, onNext: onNext)
                    }
                }
            }
            .id(step.id)
            .transition(Motion.turn(forward: isForward, reduceMotion: reduceMotion))
        }
    }
}
