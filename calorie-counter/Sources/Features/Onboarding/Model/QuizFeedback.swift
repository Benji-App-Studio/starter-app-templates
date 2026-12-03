import Foundation

/// The bottom sheet that confirms an answer changed the plan.
struct QuizFeedback {
    let systemImage: String
    let title: String
    let body: (QuizAnswers) -> String
    /// Shown only when this holds for the answers.
    var when: (QuizAnswers) -> Bool = { _ in true }
}
