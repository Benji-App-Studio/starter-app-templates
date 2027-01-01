import Foundation

/// One page of the quiz. The id is also the key of its answer.
struct QuizStep: Identifiable {
    enum Kind {
        case welcome, name, body, target, plan
        case question(QuizQuestion)
    }

    let id: String
    let kind: Kind
    /// What Berry does next to the donut.
    var mood = BerryMood.stand
    /// Pages that only follow certain answers.
    var include: (QuizAnswers) -> Bool = { _ in true }
}
