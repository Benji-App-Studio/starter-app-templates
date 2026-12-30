import SwiftUI

/// One easing family (`.smooth`, which never overshoots) and a few durations. Nothing loops except
/// the breathing guide, which is the exercise itself and stops under Reduce Motion.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.5)
    /// An onboarding step or a test question replacing the last one.
    static let step = Animation.smooth(duration: 0.4)
    /// Selection, press and toggle feedback.
    static let quick = Animation.smooth(duration: 0.22)
    /// A card leaving after a swipe, a sheet-like panel arriving.
    static let card = Animation.smooth(duration: 0.35)
    /// Bars and rings filling once when a chart appears.
    static let fill = Animation.smooth(duration: 0.8)
    /// The streak flame and number arriving.
    static let celebrate = Animation.smooth(duration: 0.6)
    /// How long a toast stays.
    static let toastHold = Duration.seconds(2)
    /// The passcode screen leaving, in its own window.
    static let lockFade = 0.25
    /// One phase of a breath, as long as the pattern asks. Even at both ends, as a breath is.
    static func breath(_ seconds: Int) -> Animation { .easeInOut(duration: Double(seconds)) }
    /// How far new content rises as it fades in.
    static let rise: CGFloat = 12

    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    static func respecting(_ reduceMotion: Bool, _ animation: Animation) -> Animation {
        reduceMotion ? .linear(duration: 0.01) : animation
    }
}
