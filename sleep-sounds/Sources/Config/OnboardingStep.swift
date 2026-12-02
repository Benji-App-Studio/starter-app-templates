import Foundation

struct OnboardingStep: Identifiable, Hashable {
    enum Kind: Hashable {
        case welcome
        case question(OnboardingQuestion)
        /// The computed "your night" step, built from the answers before the paywall.
        case plan
    }

    let id: String
    let title: String
    let body: String
    let kind: Kind

    var question: OnboardingQuestion? {
        if case .question(let question) = kind { question } else { nil }
    }
}
