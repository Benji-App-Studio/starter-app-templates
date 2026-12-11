import SwiftUI

/// One motion family: `.smooth` with no overshoot, 150–350 ms. Every animation in the app reads a
/// token here. With Reduce Motion on, movement turns into a crossfade and loops stop.
enum Motion {
    /// Root changes (onboarding, paywall, app), onboarding steps, game phases.
    static let screen = Animation.smooth(duration: 0.35)
    /// A selection, a toggle, a tab or chip changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: a progress bar, a gauge, the score.
    static let value = Animation.smooth(duration: 0.35)
    /// Clock and countdown digits.
    static let tick = Animation.smooth(duration: 0.25)
    /// The green or red flash after an answer.
    static let feedback = Animation.smooth(duration: 0.18)
    /// Rings and the radar drawing in once.
    static let draw = Animation.smooth(duration: 0.9)
    /// Pip's idle breath on the welcome page, one way; it reverses, so a full breath is twice this.
    static let breath = Animation.smooth(duration: 2.8)
    static let breathScale: CGFloat = 1.025
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12
    /// How far the "+10" floats up after a correct answer.
    static let pop: CGFloat = 16

    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    /// The achievement banner slides down from the top; with Reduce Motion it fades.
    static func bannerTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity)
    }

    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}
