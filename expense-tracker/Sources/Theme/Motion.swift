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
    /// Tick bars and budget lines filling to their value, like ink spreading; no overshoot.
    static let fill = Animation.smooth(duration: 0.35)
    /// The Insights donut drawing itself clockwise, once.
    static let draw = Animation.smooth(duration: 0.35)
    /// The paywall heart's single beat: up, then back.
    static let beatUp: TimeInterval = 0.15
    static let beatDown: TimeInterval = 0.2
    static let beatScale: CGFloat = 1.05
    /// The Welcome sprig rising into place.
    static let rise = Animation.smooth(duration: 0.35)
    static let riseDistance: CGFloat = 10
    /// Review cards drifting past on the social-proof step, points per second.
    static let reviewDrift: Double = 22

    /// A transaction row being logged slides down from the top and fades in; a deleted one fades.
    static func rowTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .opacity)
    }

    /// New content rises a few points as it fades in; old content only fades.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: 12)), removal: .opacity)
    }
}
