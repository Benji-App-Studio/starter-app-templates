import Foundation

/// What a step shows. The order of steps is in `OnboardingConfig.steps`.
enum OnboardingStepKind: Hashable, Sendable {
    /// The first screen: art, a headline and Get started.
    case welcome
    /// Art with a Yes and a No button; both move on.
    case yesNo(art: String)
    /// The face with the seven area bubbles around it. Multi choice.
    case areas
    /// Goal cards with a picture; pick one, then Continue.
    case goal
    /// One answer; tapping it moves on.
    case single([OnboardingOption])
    /// Several answers, then Continue.
    case multi([OnboardingOption])
    case name
    case age
    /// The page before the camera opens.
    case photoIntro
    /// The Day 1 photo: camera, or its unavailable and denied states. Can be skipped.
    case photo
    /// A short celebration that moves on by itself.
    case celebrate
    /// Two fact cards.
    case facts
    /// Three profiles: today, day 7, day 21.
    case reach
    /// A carousel of before/after cards with a quote.
    case testimonials
    /// A full-screen picture with the question over it and No / Yes.
    case scene(art: String)
    /// Four lines fill, then onboarding ends.
    case loader
}
