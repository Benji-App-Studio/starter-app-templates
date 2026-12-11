import Foundation

struct QuizQuestion: Identifiable, Sendable {
    var id: String { prompt }
    let prompt: String
    let options: [String]
    let correct: Int
    let explanation: String
}
