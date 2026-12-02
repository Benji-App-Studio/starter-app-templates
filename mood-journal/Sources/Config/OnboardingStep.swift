import Foundation

struct OnboardingStep: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let body: String
    let kind: OnboardingStepKind

    var question: OnboardingQuestion? {
        if case .question(let question) = kind { question } else { nil }
    }
}
