import Foundation

struct OnboardingStep: Identifiable, Hashable, Sendable {
    /// The answer key for questions; a stable name for the rest.
    let id: String
    let title: String
    var subtitle: String?
    var section: OnboardingSection?
    /// What Biscuit does on the stage above it.
    var pose: MascotPose = .sit
    let kind: OnboardingStepKind

    var isQuestion: Bool {
        switch kind {
        case .welcome, .interstitial, .loader: false
        default: true
        }
    }

    /// His height as a part of the stage's.
    var dogPart: Double {
        switch kind {
        case .welcome: 0.56
        case .interstitial(.goodCompany): 0.58
        default: 0.76
        }
    }
}
