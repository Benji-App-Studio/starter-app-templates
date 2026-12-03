import Foundation

/// A full-screen interstitial: art, a serif title, body copy and a Next button on a section tint.
struct QuizInfo {
    var art: String?
    let title: (QuizAnswers) -> String
    var body: (QuizAnswers) -> String? = { _ in nil }
    /// A big highlighted figure above the title, e.g. "+32%".
    var figure: String?
    var centered = false
}
