import Foundation

struct OnboardingQuestion: Sendable {
    let id: String
    let title: String
    var subtitle: String?
    let options: [OnboardingOption]
    var allowsMultiple = false
    /// A short "why we ask" card under the answers.
    var note: String?
}
