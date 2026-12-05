import SwiftUI

/// One easing family and a few duration tokens for the whole app. No overshoot: motion answers an action
/// and settles, it never wobbles. Every moving transition has an opacity-only Reduce Motion fallback.
enum Motion {
    enum Duration {
        static let quick: Double = 0.18
        static let step: Double = 0.34
        static let card: Double = 0.3
        static let screen: Double = 0.45
        static let fill: Double = 0.7
        /// One half-cycle of the running-timer dot.
        static let pulse: Double = 1.2
        /// One half-cycle of the sleep stars while the timer runs.
        static let twinkle: Double = 1.6
    }

    /// Root changes: onboarding to the app.
    static let screen = Animation.smooth(duration: Duration.screen)
    /// Content changing in place, like the next onboarding question.
    static let step = Animation.smooth(duration: Duration.step)
    /// Cards expanding, rows appearing.
    static let card = Animation.smooth(duration: Duration.card)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: Duration.quick)
    /// Bars and rings filling from zero.
    static let fill = Animation.smooth(duration: Duration.fill)
    /// The running-timer dot, breathing while a timer runs.
    static let pulse = Animation.smooth(duration: Duration.pulse).repeatForever(autoreverses: true)
    /// The sleep stars, twinkling while the sleep timer runs.
    static let twinkle = Animation.smooth(duration: Duration.twinkle).repeatForever(autoreverses: true)

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: 10)), removal: .opacity)
    }

    /// Rows that appear inside a card: they grow down from the row above.
    static func rowTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top))
    }

    /// The animation to use, or none under Reduce Motion for movement that is decoration only.
    static func respecting(_ reduceMotion: Bool, _ animation: Animation) -> Animation? {
        reduceMotion ? nil : animation
    }
}
