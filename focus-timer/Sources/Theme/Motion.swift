import SwiftUI

/// Deepflow's tempo: soft and storybook, never springy. One curve family (a critically damped
/// spring, or `.smooth`) and a few durations; nothing overshoots.
enum Motion {
    /// Root changes: story to room.
    static let screen = Animation.spring(duration: 0.35, bounce: 0)
    /// The next story beat, a card swapping content, a timer state.
    static let step = Animation.spring(duration: 0.32, bounce: 0)
    /// Selection and press feedback, a digit rolling.
    static let quick = Animation.spring(duration: 0.28, bounce: 0)
    /// A card dropping in over the room.
    static let card = Animation.spring(duration: 0.35, bounce: 0)
    /// The reward counting up on the result card.
    static let count = Animation.smooth(duration: 0.35)
    /// The room dimming when a session starts. Longer on purpose: an ambient change, not feedback.
    static let tint = Animation.smooth(duration: 0.6)
    /// The pet's idle breathing: a slow, endless rise and fall.
    static let breathe = Animation.easeInOut(duration: 1.8).repeatForever(autoreverses: true)
    /// Clouds crossing the sky: a few points, very slowly, back and forth.
    static let drift = Animation.easeInOut(duration: 16).repeatForever(autoreverses: true)
    static let driftDistance: CGFloat = 36
    /// One pose of the pet melting into the next.
    static let pose = Animation.smooth(duration: 0.25)
    /// Treats flying to their pill: how long each one takes and how far apart they start.
    static let flight: TimeInterval = 0.7
    static let flightGap: TimeInterval = 0.06
    /// How long the pet keeps smiling after a tap.
    static let tapStay: Duration = .seconds(2.6)
    /// How far tapped furniture leans, in degrees.
    static let lean = 5.0
    /// Letters typing into a speech bubble.
    static let typeInterval: Duration = .milliseconds(22)
    /// A new story step's words wait until the last step's words have faded.
    static let typeWait: Duration = .milliseconds(220)
    /// The story's first batch: how long the button is held.
    static let firstBake = Animation.linear(duration: 2.6)
    static let firstBakeStay: Duration = .seconds(2.6)
    static let toastStay: Duration = .seconds(2.2)
    /// The reward waits for its card to land before counting up.
    static let countDelay: Duration = .milliseconds(250)

    /// How far new content rises as it fades in.
    static let rise: CGFloat = 10
    /// How far a card drops from as it appears.
    static let drop: CGFloat = 28
    /// How far the pet rises while breathing.
    static let breath: CGFloat = 4
    /// The size decorate markers grow from.
    static let markerFrom: CGFloat = 0.6
    /// The size furniture settles from when placed.
    static let placeFrom: CGFloat = 0.9
    /// How far the next pet look slides in from.
    static let slide: CGFloat = 40
    /// The size the lock badge grows from.
    static let badgeFrom: CGFloat = 0.8

    /// New content rises a few points as it fades in; old content only fades.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    /// Cards drop in from a little above and fade; with Reduce Motion they only fade.
    static func cardTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: -drop)).combined(with: .scale(scale: 0.96)),
                removal: .opacity.combined(with: .scale(scale: 0.98))
            )
    }

    /// Something that grows into place from `scale`, about its own centre; a fade with Reduce Motion.
    static func popTransition(from scale: CGFloat, reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: scale))
    }

    /// The next look slides in from the side of the arrow pressed; the old one only fades, so a
    /// quick reversal never sends it the wrong way. A fade with Reduce Motion.
    static func carouselTransition(forward: Bool, reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(x: forward ? slide : -slide)), removal: .opacity)
    }
}
