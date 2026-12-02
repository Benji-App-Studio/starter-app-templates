import Foundation

struct OnboardingStep: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    /// Single-choice question. The button stays disabled until an option is picked.
    var question: OnboardingQuestion?
    /// The closing step computes "your plan" from the answers instead of showing `body`.
    var isPlan = false
}
