import SwiftUI

/// One motion family: `.smooth` springs with no bounce. Nothing overshoots; motion answers an
/// action and settles. Every caller passes Reduce Motion so movement becomes a plain fade.
enum Motion {
    /// Root changes: onboarding to paywall to tour to app.
    static let screen = Animation.smooth(duration: 0.6)
    /// The next onboarding page, the next chat bubble.
    static let step = Animation.smooth(duration: 0.45)
    /// Selection and press feedback. Short, so a tap never feels late.
    static let quick = Animation.smooth(duration: 0.22)
    /// Levels and arcs following a value (volume, the loader ring, the reinforcement curve).
    static let level = Animation.spring(duration: 0.35, bounce: 0)
    /// The loader ring and the curve drawing in.
    static let build = Animation.smooth(duration: 2.4)

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: 12)),
                removal: .opacity
            )
    }

    /// The motion to use, or none when Reduce Motion is on.
    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}
