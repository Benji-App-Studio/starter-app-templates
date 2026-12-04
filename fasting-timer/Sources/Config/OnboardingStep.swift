import Foundation

struct OnboardingStep: Identifiable, Hashable, Sendable {
    /// The answer key for questions; a stable name for the rest.
    let id: String
    let title: String
    var subtitle: String?
    let kind: OnboardingStepKind
}
