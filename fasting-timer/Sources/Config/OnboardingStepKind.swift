import Foundation

enum OnboardingStepKind: Hashable, Sendable {
    case welcome
    case single([OnboardingOption])
    case multi([OnboardingOption])
    case info(OnboardingVisual)
    /// A section opener on the warm hero fill, with a "Let's go!" button. Each one starts a new
    /// segment of the progress bar.
    case hero(MascotPose)
    case birthday, height, weight, target, name, eatingWindow
    /// "Do you relate to the statement below?": the statement in a tinted quote card with Pip,
    /// answered with two equal No / Yes buttons. Either answer advances.
    case statement(MascotPose)
    /// "Do you want …?": a large scene, a narrow outlined No and a wide Yes. Either advances.
    case wish(MascotPose)
    case notifications
    case loader
}
