import SwiftUI

/// One motion family: `.smooth` with no overshoot, 150–350 ms. Every animation in the app reads a
/// token here. With Reduce Motion on, movement turns into a crossfade and loops stop.
enum Motion {
    /// Root changes (onboarding, paywall, app), onboarding steps, lesson cards.
    static let screen = Animation.smooth(duration: 0.35)
    /// A selection, a toggle, a tab or chip changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: a progress bar, a ring, a count.
    static let value = Animation.smooth(duration: 0.35)
    /// The tuner needle following the pitch. Short so it tracks a moving note without lag.
    static let needle = Animation.smooth(duration: 0.22)
    /// The green or red flash after an answer, a string turning tuned.
    static let feedback = Animation.smooth(duration: 0.18)
    /// A metronome beat lighting and fading.
    static let beat = Animation.smooth(duration: 0.12)
    /// Rings and stars drawing in once.
    static let draw = Animation.smooth(duration: 0.8)
    /// The idle glow on the onboarding art, one way; it reverses, so a full cycle is twice this.
    static let breath = Animation.smooth(duration: 2.6)
    static let breathScale: CGFloat = 1.02
    /// The very slow push-in on full-bleed photos (the welcome slide, the plans hero), one way.
    static let kenBurns = Animation.smooth(duration: 14)
    static let kenBurnsScale: CGFloat = 1.06
    /// The slow turn of the rays behind a game level's intro, one ray-width per cycle so the loop
    /// is seamless. Linear on purpose: it is ambient, not a response.
    static let drift = Animation.linear(duration: 30)
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12
    /// The pause after an answer before the next question.
    static let answerHold: Duration = .milliseconds(900)

    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    /// Lesson cards and slides move sideways like pages; with Reduce Motion they crossfade.
    static func pageTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(x: 24)), removal: .opacity.combined(with: .offset(x: -24)))
    }

    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}
