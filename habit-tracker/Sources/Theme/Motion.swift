import SwiftUI

/// Daily Dots moves softly: one smooth (critically damped) family between 0.2 and 0.6 s, with nothing
/// overshooting. Every view that animates checks Reduce Motion and falls back to a fade or no motion.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.3)
    /// Content changing in place: the next onboarding step, a card turning done.
    static let step = Animation.smooth(duration: 0.28)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.2)
    /// Rings and bars filling to a new value.
    static let fill = Animation.smooth(duration: 0.45)
    /// The onboarding happiness curve drawing itself once.
    static let draw = Animation.smooth(duration: 1.2)
    /// The feature mockups in onboarding change every this long.
    static let mockupInterval = Duration.seconds(2.2)
    /// The coach-mark carousel and plan carousel snap.
    static let page = Animation.spring(duration: 0.35, bounce: 0)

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
}
