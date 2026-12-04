import Foundation

/// One question on the plan page's FAQ list.
struct OnboardingFAQ: Identifiable, Hashable, Sendable {
    var id: String { question }
    let question: String
    let answer: String
}
