import Foundation

/// How a question is answered: a five-step agree scale, or one of a few written options.
enum AnswerStyle {
    case likert, choice

    static let likertLabels = ["Strongly disagree", "Disagree", "Neutral", "Agree", "Strongly agree"]
}
