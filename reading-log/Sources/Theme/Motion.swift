import SwiftUI

/// One motion family: `.smooth` with no overshoot, 150–350 ms. Every animation in the app reads a
/// token here. With Reduce Motion on, movement turns into a crossfade and loops stop.
nonisolated enum Motion {
    /// Root changes (onboarding, paywall, app) and onboarding steps.
    static let screen = Animation.smooth(duration: 0.35)
    /// A selection, a toggle, a tab or chip changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: a ring, a bar, a progress line.
    static let value = Animation.smooth(duration: 0.35)
    /// The clock digits once a second.
    static let tick = Animation.smooth(duration: 0.25)
    /// A chart or curve drawing in once on first appear.
    static let draw = Animation.smooth(duration: 0.9)
    /// The paywall carousel moving to the next slide.
    static let slide = Animation.smooth(duration: 0.35)
    /// Seconds each paywall slide stays before the carousel moves on.
    static let slideHold: Double = 3.2
    /// Wait after arriving in the app before asking for a rating.
    static let reviewDelay: Double = 1.2
    /// Seconds each line of the "preparing" loader takes.
    static let loaderLine: Double = 1.1
    /// The mascot's idle breath: one cycle in seconds and how far it grows.
    static let breath: Double = 3.2
    static let breathScale: CGFloat = 1.025
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12
    /// Delay between staggered items (checklist lines, cards).
    static let stagger: Double = 0.08

    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}
