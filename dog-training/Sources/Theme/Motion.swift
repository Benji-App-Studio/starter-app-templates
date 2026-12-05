import SwiftUI

/// One motion family: `.smooth` with no overshoot, 150–350 ms. Every animation in the app reads a
/// token here. With Reduce Motion on, movement turns into a crossfade and loops stop.
enum Motion {
    /// Root changes (onboarding, paywall, app), onboarding steps and lesson pages.
    static let screen = Animation.smooth(duration: 0.35)
    /// A selection, a toggle, a tab or chip changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: a progress bar, the timer ring, the level bar.
    static let value = Animation.smooth(duration: 0.35)
    /// The timer digits once a second.
    static let tick = Animation.smooth(duration: 0.25)
    /// The clicker button pressing in and back.
    static let click = Animation.smooth(duration: 0.12)
    /// Biscuit's idle breath on the welcome page, one way; it reverses, so a full breath is twice this.
    static let breath = Animation.smooth(duration: 2.4)
    static let breathScale: CGFloat = 1.02
    /// Each line of the "Creating your program" loader filling.
    static let loaderLine: Double = 1.5
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12

    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    /// Lesson pages move sideways; with Reduce Motion they crossfade.
    static func pageTransition(forward: Bool, reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        let edge: Edge = forward ? .trailing : .leading
        return .asymmetric(insertion: .move(edge: edge).combined(with: .opacity),
                           removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity))
    }

    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}
