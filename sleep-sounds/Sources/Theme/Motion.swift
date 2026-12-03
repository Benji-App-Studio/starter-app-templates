import SwiftUI

/// One motion family: `.smooth` springs that never overshoot. Motion answers an
/// action and settles. Every caller passes Reduce Motion so movement becomes a plain fade.
enum Motion {
    /// Root changes: onboarding to paywall to tour to app.
    static let screen = Animation.smooth(duration: 0.6)
    /// The next onboarding page, the next chat bubble.
    static let step = Animation.smooth(duration: 0.45)
    /// Selection and press feedback. Short, so a tap never feels late.
    static let quick = Animation.smooth(duration: 0.22)
    /// Levels and arcs following a value (volume, the loader ring, the reinforcement curve).
    static let level = Animation.smooth(duration: 0.35)
    /// The loader ring and the curve drawing in.
    static let build = Animation.smooth(duration: 2.4)
    /// A countdown or clock digit rolling over.
    static let tick = Animation.smooth(duration: 0.3)
    /// Dozy breathing while the welcome page waits: one slow in, one slow out.
    static let breath = Animation.smooth(duration: 3.2)
    /// How far Dozy swells on each breath.
    static let breathScale: CGFloat = 1.025
    /// The favourite heart starts this small and grows to full size.
    static let badgeStartScale: CGFloat = 0.6

    /// A deleted row leaves towards the trailing edge; with Reduce Motion it only fades.
    static func rowTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .asymmetric(insertion: .opacity, removal: .opacity.combined(with: .move(edge: .trailing)))
    }

    /// A small badge grows in as it fades in.
    static func badgeTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: badgeStartScale))
    }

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
