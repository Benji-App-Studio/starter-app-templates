import SwiftUI

/// One easing family for the whole app: `.smooth`, never an overshoot. Motion answers an action and
/// settles. Every animation reads a token here, and with Reduce Motion on, movement becomes a
/// crossfade and loops stop.
enum Motion {
    /// The app opens or goes back to the first screen.
    static let screen = Animation.smooth(duration: 0.35)
    /// Content changing in place: the next answer, a form that opens.
    static let step = Animation.smooth(duration: 0.3)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// A value moving: progress bars and the points bar.
    static let value = Animation.smooth(duration: 0.35)
    /// The countdown digits and the ring, once a second.
    static let tick = Animation.smooth(duration: 0.25)
    /// The ring of a hold, which fills evenly from one second to the next.
    static let second = Animation.linear(duration: 1)
    /// Noa and her mat glide over the floor: slow to start, slow to stop.
    static let glide = Animation.timingCurve(0.6, 0, 0.2, 1, duration: 1.1)
    /// She turns to the other side.
    static let turn = Animation.timingCurve(0.45, 0, 0.25, 1, duration: 0.9)
    /// The light in the room changes.
    static let light = Animation.easeInOut(duration: 1.6)
    /// Words write themselves in, and the old ones go first.
    static let write = Animation.easeOut(duration: 0.7)
    static let wordsOut = Animation.easeIn(duration: 0.18)
    /// A page leaves the room when a class starts, and comes back after it.
    static let leave = Animation.timingCurve(0.5, 0, 0.6, 1, duration: 0.55)
    static let arrive = Animation.timingCurve(0.2, 0.7, 0.2, 1, duration: 0.75)
    static let leaving: Duration = .milliseconds(560)
    /// A stripe is woven, a mat rolls out.
    static let weave = Animation.timingCurve(0.3, 0, 0.3, 1, duration: 2.2)
    /// A mat rolls out over the floor.
    static let unroll = Animation.timingCurve(0.25, 0.1, 0.15, 1, duration: 1.3)
    /// The parts of a new page come up from the paper, one after another.
    static let rise = Animation.timingCurve(0.2, 0.7, 0.2, 1, duration: 0.55)
    /// After an answer, Noa gets into its pose before the next question comes.
    static let answer: Duration = .milliseconds(950)
    /// How long a toast stays before it fades.
    static let toast: Duration = .seconds(2.5)
    /// How far new content rises while it fades in.
    static let stepRise: CGFloat = 10

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: stepRise)),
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
