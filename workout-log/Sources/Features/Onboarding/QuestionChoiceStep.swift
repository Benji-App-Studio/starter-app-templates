import SwiftUI

/// A plain list question: Kip's bubble, the optional title and the option cards.
struct QuestionChoiceStep: View {
    let question: OnboardingQuestion

    var body: some View {
        QuestionPage(bubble: question.bubble, title: question.title) {
            ChoiceList(question: question)
        }
    }
}
