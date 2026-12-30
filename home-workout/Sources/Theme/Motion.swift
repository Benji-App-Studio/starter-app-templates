import SwiftUI

/// One easing family for the whole app: `.smooth`, never an overshoot. Motion answers an action
/// and settles. Every animation reads a token here, and with Reduce Motion on, movement becomes a
/// crossfade and loops stop.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.45)
    /// Content changing in place, like the next onboarding question or the next move.
    static let step = Animation.smooth(duration: 0.34)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// A value moving: progress bars, the plan bar, a heart filling.
    static let value = Animation.smooth(duration: 0.35)
    /// The countdown digits and the ring, once a second.
    static let tick = Animation.smooth(duration: 0.25)
    /// How long the "Building your plan" step runs before moving on.
    static let building: Double = 3.2
    /// How long the confetti falls on the finish screen.
    static let confetti: Double = 2.4
    /// Seconds for one breath of the partner in a hold, like the plank.
    static let breath: Double = 3.6
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12

    /// Old content fades out first, then new content fades in and rises a few points. They never
    /// overlap, so two texts are never drawn over each other.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        let arrival: AnyTransition = reduceMotion ? .opacity : .opacity.combined(with: .offset(y: rise))
        return .asymmetric(
            insertion: arrival.animation(step.delay(0.12)),
            removal: .opacity.animation(.smooth(duration: 0.12))
        )
    }

    /// The animation to use, or none under Reduce Motion.
    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}

/// A press response: a slight dim and scale-down that settles without overshoot.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
