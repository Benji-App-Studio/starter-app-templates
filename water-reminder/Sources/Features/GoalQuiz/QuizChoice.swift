import Foundation

/// An answer the quiz lists with a title and a symbol.
protocol QuizChoice {
    var title: String { get }
    var symbol: String { get }
}

extension Sex: QuizChoice {}
extension Activity: QuizChoice {}
extension Weather: QuizChoice {}
