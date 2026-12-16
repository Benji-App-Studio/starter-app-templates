import Foundation

/// The bottom sheet that confirms an answer changed the plan.
struct QuizFeedback: Identifiable {
    /// A small illustration in the round badge, from the asset catalog.
    let art: String
    let title: String
    let body: (QuizAnswers) -> String
    /// Shown only when this holds for the answers.
    var when: (QuizAnswers) -> Bool = { _ in true }

    var id: String { title }

    /// The small corner badge: a tick when the plan changed, a plus when something was added to it.
    var badge: String { title.hasPrefix("Added") ? "plus" : "checkmark" }
}
