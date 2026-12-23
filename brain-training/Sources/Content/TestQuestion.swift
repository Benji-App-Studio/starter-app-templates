import Foundation

/// One item in a self-check. Scale items are answered on the 0–4 frequency scale; quiz items have
/// options with exactly one correct answer.
struct TestQuestion: Identifiable, Hashable, Sendable {
    let id: Int
    let symbol: String
    let text: String
    var options: [String] = []
    var answer: Int?

    var isQuiz: Bool { !options.isEmpty }
}
