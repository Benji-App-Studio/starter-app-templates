import Foundation

struct OnboardingStep: Identifiable, Hashable {
    enum Kind: Hashable {
        case welcome
        case socialProof
        case beforeAfter
        case question(OnboardingQuestion)
        /// The rising "your sleep in 7 days" curve after the first answer.
        case reinforcement
        /// The sleep-goal ruler, stored in `AppModel.goalMinutes`.
        case goalRuler
        case fact
        case feature(FeatureSlide)
        /// "Preparing your sleep plan": a ring fills while the stat cards show, then it moves on.
        case loader
    }

    let id: String
    var kicker: String?
    let title: String
    let body: String
    let kind: Kind

    var question: OnboardingQuestion? {
        if case .question(let question) = kind { question } else { nil }
    }

    /// Questions show Skip; info pages show the round arrow.
    var isQuestion: Bool {
        switch kind {
        case .question, .goalRuler: true
        default: false
        }
    }
}
