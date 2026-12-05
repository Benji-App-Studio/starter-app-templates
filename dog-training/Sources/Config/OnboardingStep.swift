import Foundation

struct OnboardingStep: Identifiable, Hashable, Sendable {
    /// The answer key for questions; a stable name for the rest.
    let id: String
    let title: String
    var subtitle: String?
    var section: OnboardingSection?
    /// Biscuit above the question, when the step has a picture.
    var pose: MascotPose?
    let kind: OnboardingStepKind
}
