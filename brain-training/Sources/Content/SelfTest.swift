import SwiftUI

/// A self-check: a short set of questions with a plain-language report. Not a medical or
/// psychological assessment; every test says so before it starts.
struct SelfTest: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let minutes: Int
    let symbol: String
    let category: SkillCategory
    let about: String
    let whatYouGet: [String]
    let questions: [TestQuestion]
    /// Ordered by `from`, lowest first.
    let bands: [ResultBand]
    let isFree: Bool
    /// What the score means, shown under the number ("Focus strain", "Correct answers").
    let scoreLabel: String

    var isQuiz: Bool { questions.first?.isQuiz ?? false }

    /// Scale items score 0–4 each; quiz items 1 when right.
    var maxScore: Int { isQuiz ? questions.count : questions.count * 4 }

    func band(for score: Int) -> ResultBand {
        bands.last { score >= $0.from } ?? bands[0]
    }

    static let disclaimer = "This self-check is for curiosity and reflection only. It is not a medical, psychological or IQ assessment, and it cannot diagnose anything. If something worries you, talk to a qualified professional."

    static let scale = ["Never", "Rarely", "Sometimes", "Often", "Very often"]
}
