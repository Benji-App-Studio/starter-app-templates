import Foundation

struct OnboardingStep: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    /// Single-choice question. The button stays disabled until an option is picked.
    var question: OnboardingQuestion?
}
