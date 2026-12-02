import SwiftUI

/// Lean Hours moves slowly, like the night: one easing family (ease-out), 0.5 to 0.6 s for anything
/// that changes, 0.2 s for press feedback. Nothing overshoots, springs back or loops.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.easeOut(duration: 0.6)
    /// The next onboarding question appearing in place.
    static let step = Animation.easeOut(duration: 0.5)
    /// The ring's arc moving to a new value (start, plan change, an onboarding answer).
    static let ring = Animation.easeOut(duration: 0.6)
    /// The clock digits rolling once a second.
    static let tick = Animation.easeOut(duration: 0.5)
    /// Selection and press feedback.
    static let quick = Animation.easeOut(duration: 0.2)

    /// How long a finger stays on the hold button before a fast starts.
    static let holdDuration: Double = 0.8
    /// The hold dial filling while the finger is down; it lands at the moment the fast starts.
    static let holdFill = Animation.easeOut(duration: holdDuration)
    /// Released early: the dial drains back to empty.
    static let holdDrain = Animation.easeOut(duration: 0.5)

    /// How far new onboarding content rises while it fades in.
    static let stepRise: CGFloat = 8

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: stepRise)),
                removal: .opacity
            )
    }
}
