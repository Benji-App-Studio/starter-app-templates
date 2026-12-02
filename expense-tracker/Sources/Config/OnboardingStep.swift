import Foundation

struct OnboardingStep: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    /// Single-choice question. The button stays disabled until an option is picked.
    var question: OnboardingQuestion?
    /// The closing step: the plan computed from the answers instead of a question.
    var isPlan = false
}
