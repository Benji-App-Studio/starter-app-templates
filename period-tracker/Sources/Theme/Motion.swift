import SwiftUI

/// One motion family: `.smooth` with no overshoot, 150–350 ms. Every animation in the app reads a
/// token here. With Reduce Motion on, movement turns into a crossfade and loops stop.
enum Motion {
    /// Root changes (onboarding to app) and onboarding steps.
    static let screen = Animation.smooth(duration: 0.35)
    /// A selection, a toggle, a tab or chip changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: a ring, a progress bar, a countdown number.
    static let value = Animation.smooth(duration: 0.35)
    /// The routine timer digits once a second.
    static let tick = Animation.smooth(duration: 0.25)
    /// How long each stage of the "building your plan" loader shows.
    static let loaderStage: Duration = .seconds(1.3)
    /// How long the splash holds before the welcome screen.
    static let splashHold: Duration = .seconds(1.4)
    /// How long the splash takes to fade out, so it is gone before the welcome screen fades in.
    static let splashFade: Duration = .seconds(0.35)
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
