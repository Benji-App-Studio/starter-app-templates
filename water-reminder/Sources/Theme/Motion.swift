import SwiftUI

/// Sipwell's tempo: friendly and quick, never bouncy. One curve family (`smooth`, a spring with zero
/// overshoot). Under Reduce Motion, or with Animations off in Settings, moves become fades and the
/// character stops rippling.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.5)
    /// Content changing in place: the next onboarding page, a card appearing.
    static let step = Animation.smooth(duration: 0.4)
    /// Selection changes.
    static let quick = Animation.smooth(duration: 0.3)
    /// A card or sheet rising from the bottom of a step.
    static let sheet = Animation.smooth(duration: 0.45)
    /// The slow breathing halo that points at the first drink.
    static let halo = Animation.smooth(duration: 0.9).repeatForever(autoreverses: true)
    /// A finger on a button.
    static let press = Animation.smooth(duration: 0.18)
    /// The character filling after a drink, or emptying after an edit.
    static let fill = Animation.smooth(duration: 0.9)
    /// The loader's bars, one after another.
    static let loaderBar = Animation.smooth(duration: 1.1)
    /// How long the add sheet stays after the person taps + before it closes, so the cup visibly tops up.
    static let addLinger: Duration = .milliseconds(350)
    /// How long the highlight line on the paywall stays before the next one.
    static let highlightHold: Duration = .seconds(2.4)
    /// The intro carousel's page time.
    static let introHold: Duration = .seconds(2.6)
    /// After the first sip in onboarding, how long the filled character shows before moving on.
    static let firstSipHold: Duration = .milliseconds(1600)
    /// How long confetti falls.
    static let confettiSeconds = 2.6

    /// New content rises a few points as it fades in; old content only fades.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: 12)), removal: .opacity)
    }
}
