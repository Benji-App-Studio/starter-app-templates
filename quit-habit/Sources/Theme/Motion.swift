import SwiftUI

/// One smooth family, 150–350 ms, nothing overshoots. Every curve has a Reduce Motion fallback:
/// movement becomes a plain fade (or nothing) through `Motion.transition` and `Motion.reduced`.
enum Motion {
    /// Root changes and full-screen covers.
    static let screen = Animation.smooth(duration: 0.35)
    /// Content changing in place: the next onboarding question, a flow step.
    static let step = Animation.smooth(duration: 0.3)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// Bars and rings filling toward a new value.
    static let fill = Animation.smooth(duration: 0.35)
    /// Celebrations: the badge rising in.
    static let reveal = Animation.smooth(duration: 0.35)
    /// How long the plan loader runs before it moves on by itself.
    /// The onboarding loader bar fills over most of its 2.4 s.
    static let loaderFill = Animation.smooth(duration: 2.2)
    static let loaderDuration: Duration = .milliseconds(2_400)
    /// How long Undo stays after "I smoked" restarts the counter.
    static let undoWindow: Duration = .seconds(8)
    static let undoWindowAssistive: Duration = .seconds(20)

    /// New content rises 12 pt as it fades in; old content only fades. A crossfade under Reduce Motion.
    static func transition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: 12)), removal: .opacity)
    }

    /// The curve to use, or a short fade-only one when Reduce Motion is on.
    static func reduced(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? .linear(duration: 0.15) : animation
    }

    /// The breathing circle eases through each phase over the phase's own length.
    static func breath(seconds: Int) -> Animation {
        .easeInOut(duration: Double(seconds))
    }
}
