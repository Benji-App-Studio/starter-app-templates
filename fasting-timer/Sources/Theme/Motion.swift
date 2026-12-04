import SwiftUI

/// One motion family: `.smooth` with no overshoot, 150–350 ms. Every animation in the app reads a
/// token here. With Reduce Motion on, movement turns into a crossfade and loops stop.
enum Motion {
    /// Root changes (onboarding, paywall, app) and onboarding steps.
    static let screen = Animation.smooth(duration: 0.35)
    /// A selection, a toggle, a tab or chip changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: the ring, a bar, a gauge, a progress line.
    static let value = Animation.smooth(duration: 0.35)
    /// The clock digits once a second.
    static let tick = Animation.smooth(duration: 0.25)
    /// The offer wheel spin: a long ease-out, the one exception to the 350 ms rule, because it is
    /// the content itself. Reduce Motion skips straight to the result.
    static let wheelSpin = Animation.timingCurve(0.15, 0.85, 0.25, 1, duration: 3.2)
    /// Each line of the "Tailoring your program" loader filling.
    static let loaderLine: Double = 1.6
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12

    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}
