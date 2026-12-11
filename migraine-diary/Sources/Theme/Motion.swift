import SwiftUI

/// One motion family: `.smooth` with no overshoot, 150–350 ms for interface changes. With Reduce
/// Motion on, movement turns into a crossfade and nothing loops.
enum Motion {
    /// Root changes (onboarding, paywall, app), onboarding steps and log steps.
    static let screen = Animation.smooth(duration: 0.35)
    /// A selection, a toggle, a chip, a zone or a plan card changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: the log progress bar, the pain face, the journey bar.
    static let value = Animation.smooth(duration: 0.35)
    /// Charts drawing in once.
    static let draw = Animation.smooth(duration: 0.8)
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12
    /// The soft paywall's X waits this long before it fades in.
    static let closeDelay: Duration = .seconds(1.5)
    /// How long the duration toast stays up on the time step.
    static let toastHold: Duration = .seconds(2)
    /// How long before a chart starts drawing, so the page settles first.
    static let drawDelay: Double = 0.2
    /// The feature carousel on the paywall turns this often.
    static let carouselHold: Duration = .seconds(4)

    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    /// Log steps move sideways in the direction of travel; with Reduce Motion they crossfade.
    static func pageTransition(forward: Bool, reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        return .asymmetric(insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                           removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity))
    }

    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}
