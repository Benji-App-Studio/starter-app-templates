import SwiftUI

/// One easing family and a few durations for the whole app. No overshoot: motion answers an action
/// and settles, it never wobbles. Every view that moves reads Reduce Motion and falls back to a fade.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.4)
    /// Content changing in place, like the next onboarding question or another day.
    static let step = Animation.smooth(duration: 0.3)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// A checkmark filling, a row striking through.
    static let check = Animation.smooth(duration: 0.3)
    /// Progress bars and the wheel's highlight sliding.
    static let fill = Animation.smooth(duration: 0.35)
    /// The idle mascot breathing.
    static let breathe = Animation.easeInOut(duration: 2.6).repeatForever(autoreverses: true)

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: 12)), removal: .opacity)
    }

    /// Days and weeks: the new one comes in from the side it lies on.
    static func slide(forward: Bool, reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(x: forward ? 40 : -40)),
                removal: .opacity.combined(with: .offset(x: forward ? -40 : 40))
            )
    }
}
