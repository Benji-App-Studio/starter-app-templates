import Foundation

/// One question after the welcome page.
struct OnboardingStep: Identifiable, Sendable {
    enum Kind: Sendable {
        /// Tap one; it moves on by itself.
        case single
        /// Tap any; Continue moves on.
        case multi
        /// A wheel picker and Continue.
        case wheel
    }

    let id: String
    let kind: Kind
    let title: String
    var subtitle: String?
    let options: [OnboardingOption]
}
