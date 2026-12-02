import SwiftUI

/// Deepflow's tempo: damped and physical, like a well-made timer knob. One curve family (a spring
/// with zero bounce) and a few durations; nothing overshoots.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.spring(duration: 0.45, bounce: 0)
    /// Content changing in place: the next onboarding question, a timer state.
    static let step = Animation.spring(duration: 0.36, bounce: 0)
    /// Selection and press feedback.
    static let quick = Animation.spring(duration: 0.3, bounce: 0)
    /// The wedge settling on a minute or turning to a new length.
    static let dial = Animation.spring(duration: 0.42, bounce: 0)
    /// The screen deepening when a session starts.
    static let tint = Animation.spring(duration: 0.45, bounce: 0)
    /// The one build moment: the plan dial winding up from zero.
    static let build = Animation.spring(duration: 1.2, bounce: 0)
    /// How long the plan step shows its build before the plan appears.
    static let buildPause: Duration = .milliseconds(1300)
    /// How long Undo stays after a session is deleted.
    static let undoWindow: Duration = .seconds(6)

    /// How far new content rises as it fades in (the design limit is 12 pt).
    static let rise: CGFloat = 10

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: rise)),
                removal: .opacity
            )
    }
}
