import SwiftUI

/// Tallyo's tempo is calm: one smooth curve, 0.30–0.40 s, nothing overshoots. Motion answers an
/// action and settles. Under Reduce Motion every movement becomes a plain crossfade.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.4)
    /// Content changing in place: the next onboarding question, an answer collapsing into its line.
    static let step = Animation.smooth(duration: 0.36)
    /// A number counting to its new value.
    static let count = Animation.smooth(duration: 0.4)
    /// Selection and press feedback; the shortest the app uses.
    static let quick = Animation.smooth(duration: 0.3)
    /// How long each line of the plan waits before it is written in.
    static let planLineDelay = Duration.milliseconds(280)
    /// How long delete is held before it clears the whole amount.
    static let holdToClear: Double = 0.5

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: 10)),
                removal: .opacity
            )
    }
}
