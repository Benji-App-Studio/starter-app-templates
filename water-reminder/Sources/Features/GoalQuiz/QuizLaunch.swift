import Foundation

/// Which question the quiz sheet opens on, and whether it closes after that one.
struct QuizLaunch: Identifiable {
    let start: QuizStep
    let singleStep: Bool
    var id: Int { start.rawValue * 2 + (singleStep ? 1 : 0) }
}
