import SwiftUI

/// What a step view gets from the engine: its step, its answers, and where to go next.
struct QuizContext {
    let step: QuizStep
    let progress: Double
    let answers: Binding<QuizAnswers>
    let next: () -> Void
    let back: (() -> Void)?

    var values: QuizAnswers { answers.wrappedValue }
}
