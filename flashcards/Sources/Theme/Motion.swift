import SwiftUI

/// One easing family for the whole app. No bounce: motion answers an action and settles, it never
/// wobbles. Every move or rotation falls back to a crossfade under Reduce Motion.
enum Motion {
    /// Selection, press feedback and toggles.
    static let quick = Animation.smooth(duration: 0.18)
    /// Content changing in place: the next onboarding step, a revealed answer, list changes.
    static let step = Animation.smooth(duration: 0.3)
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.35)
    /// Card flips and the next study card.
    static let flip = Animation.spring(duration: 0.35, bounce: 0)
    /// Progress bars and rings filling.
    static let fill = Animation.smooth(duration: 0.35)

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: 10)),
                removal: .opacity
            )
    }

    /// The next study card comes in from the trailing edge; the answered one leaves to the leading edge.
    static func cardAdvance(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(x: 48)),
                removal: .opacity.combined(with: .offset(x: -48))
            )
    }

    /// Celebration art arriving: a small scale-up with a fade.
    static func pop(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.92))
    }
}

/// A press response: a slight dim and scale-down, no spring overshoot.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
