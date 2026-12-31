import Foundation

/// What the first room shows right now.
enum IntroScene: Hashable {
    case welcome
    case question(OnboardingStep)
    /// The first stretch: the offer, the stretch itself, and the end of it.
    case offer, stretching, stretched
    case plan, paywall, start
}
