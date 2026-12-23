import SwiftUI

/// One easing family for the whole app: `.smooth`, never a bounce. Motion answers an action and
/// settles. The breathing orb is the single ambient loop, and it is driven by the session clock,
/// not by an animation curve (see `BreathOrb`).
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.4)
    /// Content changing in place, like the next onboarding step.
    static let step = Animation.smooth(duration: 0.32)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// Rings, bars and charts filling once.
    static let fill = Animation.smooth(duration: 0.6)
    /// Lines drawing in (the welcome wave, the onboarding chart).
    static let draw = Animation.smooth(duration: 1.2)
    static let pressScale: CGFloat = 0.97
    /// How far new content rises as it fades in.
    static let rise: CGFloat = 12
    /// Lets a sheet finish closing before the root view changes underneath it.
    static let dismissDelay = Duration.milliseconds(350)

    /// New content rises a few points as it fades in; old content only fades.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    /// The animation to use, or a plain fade-length change under Reduce Motion.
    static func gated(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeOut(duration: 0.2) : animation
    }
}
