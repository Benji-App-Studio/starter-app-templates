import SwiftUI

/// A two-option question shown as square cards ("Have you tried other apps?", "I am…").
struct SquareQuestionStep: View {
    let question: OnboardingQuestion
    var glyphsAreSymbols = true

    var body: some View {
        QuestionPage(bubble: question.bubble, title: question.title) {
            SquarePair(question: question, glyphsAreSymbols: glyphsAreSymbols)
        }
    }
}
