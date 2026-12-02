import Foundation

struct OnboardingStep: Identifiable, Hashable {
    enum Kind: Hashable {
        case welcome, question, plan
    }

    let id: String
    let kind: Kind
    let title: String
    let body: String
    /// Single-choice question, answered by picking a tile. The button stays disabled until one is picked.
    var question: OnboardingQuestion?
}
