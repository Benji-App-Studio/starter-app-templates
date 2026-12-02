import Foundation

enum OnboardingStepKind: Hashable, Sendable {
    /// The first page: try the mood dial; the screen takes on the mood.
    case welcome
    /// A single-choice question. The button stays disabled until an option is picked.
    case question(OnboardingQuestion)
    /// The closing step: a short build moment, then the journal set up from the answers.
    case plan
}
