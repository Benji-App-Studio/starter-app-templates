import Foundation

struct QuizStep: Identifiable {
    let id: String
    /// Nil for steps without the section header (welcome, loaders, predictions, sales page).
    var section: QuizSection?
    let kind: QuizKind
    /// Steps that only follow certain answers, e.g. the event date after an event.
    var include: (QuizAnswers) -> Bool = { _ in true }
    var feedback: QuizFeedback?

    init(_ id: String, _ section: QuizSection?, _ kind: QuizKind,
         include: @escaping (QuizAnswers) -> Bool = { _ in true }, feedback: QuizFeedback? = nil) {
        self.id = id
        self.section = section
        self.kind = kind
        self.include = include
        self.feedback = feedback
    }

    /// Loaders that move on by themselves; Back skips over them.
    var isAutomatic: Bool {
        switch kind {
        case .loader, .quote, .science: true
        default: false
        }
    }

    /// The question id answers are stored under, for choice steps.
    var question: QuizQuestion? {
        if case let .choice(question) = kind { return question }
        return nil
    }
}
