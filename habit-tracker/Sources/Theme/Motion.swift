import SwiftUI

/// Daily Dots moves softly: one smooth (critically damped) family, mostly 0.2 to 0.35 s, with nothing
/// overshooting. Every view that animates checks Reduce Motion and falls back to a fade or no motion.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.3)
    /// Content changing in place: the next onboarding step, a card turning done.
    static let step = Animation.smooth(duration: 0.28)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.2)
    /// Rings, bars, charts and meters filling to a value, including the one fill-in on first appear.
    static let fill = Animation.smooth(duration: 0.35)
    /// The one exception to the short range: the onboarding happiness curve drawing itself once.
    static let draw = Animation.smooth(duration: 1.2)
    /// The feature mockups in onboarding change every this long.
    static let mockupInterval = Duration.seconds(2.2)
    /// The onboarding promises appear one after another this far apart.
    static let staggerInterval = Duration.milliseconds(350)
    /// The coach-mark carousel and plan carousel snap.
    static let page = Animation.spring(duration: 0.35, bounce: 0)
    /// The empty-state illustration breathes this slowly while idle.
    static let breathe = Animation.smooth(duration: 3.2).repeatForever(autoreverses: true)
    /// How much the idle illustration grows at the top of a breath.
    static let breatheScale: CGFloat = 1.03

    /// The streak flame's one celebration when the streak goes up: a quick swell and settle.
    static let pulsePeak: CGFloat = 1.18
    static let pulseUp: TimeInterval = 0.12
    static let pulseDown: TimeInterval = 0.18

    /// How small the Home tab icon starts as it turns into + (or back).
    static let morphScale: CGFloat = 0.8

    /// How far new content rises as it fades in.
    static let rise: CGFloat = 10

    /// New content rises a few points as it fades in; old content only fades.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: rise)),
                removal: .opacity
            )
    }

    /// An animation, or none when Reduce Motion is on.
    static func unlessReduced(_ animation: Animation, _ reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}
