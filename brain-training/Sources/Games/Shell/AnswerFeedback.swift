import Foundation

/// The last answer, so the board can flash green or red and the "+10" can float up. The id changes
/// on every answer so the same result twice still triggers feedback.
struct AnswerFeedback: Equatable {
    let id = UUID()
    let isCorrect: Bool
    let points: Int
}
