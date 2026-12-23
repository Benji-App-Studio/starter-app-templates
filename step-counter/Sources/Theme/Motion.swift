import SwiftUI

/// One easing family for the whole app: critically damped (no overshoot), 150–350 ms, with one
/// longer exception for fills that show a quantity changing, and Pip's slow idle breath.
/// Every motion has a Reduce Motion fallback, usually a plain crossfade or no movement at all.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.35)
    /// Content changing in place: the next onboarding page, a period switch, a card appearing.
    static let step = Animation.smooth(duration: 0.3)
    /// Selection, press feedback, a stepper's value.
    static let quick = Animation.smooth(duration: 0.15)
    /// Rings and bars filling to a new value.
    static let fill = Animation.smooth(duration: 0.45)
    /// Chart bars growing in when a period loads.
    static let chart = Animation.smooth(duration: 0.35)
    /// A sheet's dismissal finishes before the item it showed is deleted.
    static let dismissDelay = Duration.milliseconds(350)
    /// Pip breathes in and out while a screen waits for you.
    static let breathe = Animation.smooth(duration: 2.4).repeatForever(autoreverses: true)
    static let breatheScale: CGFloat = 1.025
    /// The "Tap Allow" arrow nudges up toward the system alert.
    static let nudge = Animation.smooth(duration: 0.7).repeatForever(autoreverses: true)
    /// A pressed card or option settles to this scale.
    static let pressScale: CGFloat = 0.97
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12
    /// The workout countdown ticks once a second.
    static let countdownTick = Duration.seconds(1)
    /// The confetti on "You're all set" falls for this long.
    static let confetti: Double = 2.2

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    /// A number or badge popping in place: scale from slightly smaller, or only fade under Reduce Motion.
    static func popTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.9))
    }

    /// The animation to use, or none under Reduce Motion.
    static func gated(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}
