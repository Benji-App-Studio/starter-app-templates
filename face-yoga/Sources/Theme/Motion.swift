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
    /// A value moving: a ring, a bar, a slider thumb.
    static let value = Animation.smooth(duration: 0.35)
    /// The player clock and countdown digits.
    static let tick = Animation.smooth(duration: 0.25)
    /// A chart or curve drawing in once.
    static let draw = Animation.smooth(duration: 0.8)
    /// Seconds each loader line takes to fill.
    static let loaderLine: Double = 1.4
    /// One slow in-and-out of the coach illustration while an exercise runs.
    static let breath: Double = 3.2
    /// How long an answer stays highlighted before a tap-to-advance question moves on.
    static let answerHold: Duration = .milliseconds(320)
    /// The player's segment filling second by second.
    static let segment = Animation.linear(duration: 1)
    /// Half a repetition: the coach breathing in, then out.
    static let halfRep = Animation.easeInOut(duration: Double(ExerciseLibrary.secondsPerRep) / 2)
    /// One confetti burst flying out and fading.
    static let confetti = Animation.easeOut(duration: 1.4)
    /// The idle breath of the coach on still pages.
    static let idleBreath = Animation.easeInOut(duration: breath)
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
