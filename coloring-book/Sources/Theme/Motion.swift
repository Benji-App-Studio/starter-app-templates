import SwiftUI

/// One easing family for the whole app: smooth, no overshoot. Motion answers an action and settles.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.45)
    /// Content changing in place, like the next onboarding question.
    static let step = Animation.smooth(duration: 0.34)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// The welcome mandala turning into place.
    static let arrive = Animation.smooth(duration: 1.4)
    /// How far the welcome mandala turns, in degrees.
    static let arriveTurn: Double = 18
    /// The ring that opens where a fill lands.
    static let rippleSeconds: Double = 0.32
    /// Scale a presented picture grows from.
    static let presentScale: CGFloat = 0.94
    /// The canvas easing back to fit after a zoom past its limits.
    static let settle = Animation.spring(duration: 0.3, bounce: 0)
    /// The loader's bar and the mosaic tiles arriving.
    static let build = Animation.smooth(duration: 2.2)
    /// How long the loader stays before the paywall.
    static let loaderSeconds: Double = 2.6
    /// How long a toast stays up.
    static let toastSeconds: Double = 1.8
    /// Scale of a card or pill while it is pressed.
    static let pressScale: CGFloat = 0.97
    /// How far a new step rises as it fades in.
    static let rise: CGFloat = 12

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
