import Foundation

/// A choice step. Copy is a function of earlier answers so lead-ins can echo them.
struct QuizQuestion {
    let id: String
    var layout: ChoiceLayout = .list
    var lead: (QuizAnswers) -> String? = { _ in nil }
    let title: (QuizAnswers) -> String
    var art: String?
    let options: (QuizAnswers) -> [QuizOption]
    /// A multi-select option that clears the others ("None").
    var exclusive: String?
}
