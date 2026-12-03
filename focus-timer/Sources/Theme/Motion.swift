import SwiftUI

/// Deepflow's tempo: soft and storybook, never springy. One curve family (a critically damped
/// spring, or `.smooth`) and a few durations; nothing overshoots.
enum Motion {
    /// Root changes: story to room.
    static let screen = Animation.spring(duration: 0.5, bounce: 0)
    /// The next story beat, a card swapping content, a timer state.
    static let step = Animation.spring(duration: 0.38, bounce: 0)
    /// Selection and press feedback.
    static let quick = Animation.spring(duration: 0.28, bounce: 0)
    /// A card dropping in over the room.
    static let card = Animation.spring(duration: 0.42, bounce: 0)
    /// The room dimming when a session starts.
    static let tint = Animation.smooth(duration: 0.6)
    /// The pet's idle breathing: a slow, endless rise and fall.
    static let breathe = Animation.easeInOut(duration: 1.8).repeatForever(autoreverses: true)
    /// Letters typing into a speech bubble.
    static let typeInterval: Duration = .milliseconds(22)
    static let toastStay: Duration = .seconds(2.2)

    /// How far new content rises as it fades in.
    static let rise: CGFloat = 10
    /// How far a card drops from as it appears.
    static let drop: CGFloat = 28
    /// How far the pet rises while breathing.
    static let breath: CGFloat = 4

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
}
