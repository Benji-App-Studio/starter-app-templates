import SwiftUI

/// One easing family for the whole app: `.smooth`, never an overshoot. Motion answers an action and
/// settles. Every animation reads a token here, and with Reduce Motion on, movement becomes a
/// crossfade and loops stop.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.35)
    /// Content changing in place: the next chat message, the next pose.
    static let step = Animation.smooth(duration: 0.3)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// A value moving: progress bars, the points bar, the building ring.
    static let value = Animation.smooth(duration: 0.35)
    /// The countdown digits and the ring, once a second.
    static let tick = Animation.smooth(duration: 0.25)
    /// One breath of the pose art in the player: in for four seconds, out for four.
    static let breath = Animation.easeInOut(duration: 4).repeatForever(autoreverses: true)
    /// How much the pose art grows on the in-breath.
    static let breathScale: CGFloat = 1.03
    /// How long Noa "types" before a message appears.
    static let typing: Duration = .milliseconds(650)
    /// The pause after Noa shares a fact, so there is time to read it.
    static let typingAfterFact: Duration = .milliseconds(2200)
    /// The same pause with Reduce Motion on: messages still arrive in order, just sooner.
    static let typingReduced: Duration = .milliseconds(200)
    /// How long the "Building your program" ring takes to fill.
    static let building: Double = 4
    /// How long the confetti falls on the finish screen.
    static let confetti: Double = 2.4
    /// How long a toast stays before it fades.
    static let toast: Duration = .seconds(2.5)
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 10

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: rise)),
                removal: .opacity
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
