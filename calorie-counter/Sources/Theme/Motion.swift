import SwiftUI

/// BiteCount's tempo: minimal. Everything settles in about 0.2 s with one smooth curve and no overshoot;
/// only the rings take 0.6 s, so a log reads as the ring trimming to its new value.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.3)
    /// Content changing in place, like the next onboarding question.
    static let step = Animation.smooth(duration: 0.2)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.16)
    /// A logged row settling into its list.
    static let row = Animation.smooth(duration: 0.25)
    /// One idle breath of a mascot, in then out.
    static let breath = Animation.smooth(duration: 1.6)
    /// How far a mascot rises on a breath.
    static let breathScale: CGFloat = 1.03
    /// A heavy label rule drawing across, once.
    static let rule = Animation.smooth(duration: 0.4)

    /// Rings trim to their new value. Under Reduce Motion they settle in the quick tempo.
    static func ring(reduceMotion: Bool) -> Animation {
        reduceMotion ? quick : .smooth(duration: 0.6)
    }

    /// A logged row slides down into its card and fades in; a deleted one only fades.
    static func rowTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .asymmetric(insertion: .opacity.combined(with: .move(edge: .top)), removal: .opacity)
    }

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: 8)),
                removal: .opacity
            )
    }
}
