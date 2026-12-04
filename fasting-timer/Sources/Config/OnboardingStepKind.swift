import Foundation

enum OnboardingStepKind: Hashable, Sendable {
    case welcome
    case single([OnboardingOption])
    case multi([OnboardingOption])
    case info(OnboardingVisual)
    /// A section opener on the warm hero fill, with a "Let's go!" button.
    case hero(MascotPose)
    case birthday, height, weight, target, name, eatingWindow
    /// "Do you relate to the statement below?" answered No / Yes, which advances.
    case statement
    case notifications
    case loader
}
