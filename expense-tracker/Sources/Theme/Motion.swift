import SwiftUI

/// Calm, settling motion: one smooth curve, 0.3–0.4 s, nothing overshoots. Under Reduce Motion
/// every movement becomes a plain crossfade.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.4)
    /// Content changing in place: the next onboarding step, a section appearing.
    static let step = Animation.smooth(duration: 0.36)
    /// Selection and press feedback; the shortest the app uses.
    static let quick = Animation.smooth(duration: 0.3)
    /// Review cards drifting past on the social-proof step, points per second.
    static let reviewDrift: Double = 22

    /// New content rises a few points as it fades in; old content only fades.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: 12)), removal: .opacity)
    }
}
