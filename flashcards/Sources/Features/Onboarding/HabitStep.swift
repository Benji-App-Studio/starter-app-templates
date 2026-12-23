import SwiftUI

/// A yes-or-no question about memory habits. Either answer moves on.
struct HabitStep: View {
    @Environment(AppModel.self) private var model
    let question: HabitQuestion
    let number: Int
    let next: () -> Void
    @State private var advancing = false

    var body: some View {
        QuestionStepLayout(title: question.text) {
            ForEach(OnboardingConfig.habitAnswers) { answer in
                OptionRow(option: answer, isSelected: model.answer(question.id) == answer.id) {
                    pick(answer.id)
                }
            }
        }
    }

    private func pick(_ id: String) {
        guard !advancing else { return }
        advancing = true
        model.answers[question.id] = id
        Task {
            try? await Task.sleep(for: .milliseconds(280))
            next()
        }
    }
}
