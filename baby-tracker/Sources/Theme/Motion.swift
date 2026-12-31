import SwiftUI

/// One easing family and a few duration tokens for the whole app. No overshoot: motion answers an action
/// and settles, it never wobbles. Every moving transition has an opacity-only Reduce Motion fallback.
enum Motion {
    enum Length {
        static let quick: Double = 0.18
        static let step: Double = 0.34
        static let card: Double = 0.3
        static let fill: Double = 0.7
        /// Until the large nest of onboarding is out of the way of the words.
        static let nestShrinks: Double = 0.24
    }

    /// What stood here leaves fast, so old and new words never lie on top of each other.
    static let leave = Animation.easeIn(duration: 0.14)
    /// What comes next follows once the old has gone.
    static let arrive = Animation.smooth(duration: 0.32).delay(0.12)
    /// The pages of the tabs sliding past each other.
    static let tab = Animation.smooth(duration: 0.42)
    /// Notes and bars that come up from the edge of the screen.
    static let drawer = Animation.smooth(duration: 0.4)
    /// Dusk or dawn moving over the bowl of the nest.
    static let dusk = Animation.smooth(duration: 1.1)

    /// The light over the whole screen between onboarding and the app.
    static let dawnComes = Animation.timingCurve(0.45, 0, 0.35, 1, duration: 0.85)
    static let dawnGoes = Animation.timingCurve(0.5, 0, 0.3, 1, duration: 0.9)

    static let frame = Duration.milliseconds(34)
    static let dawnHolds = Duration.milliseconds(40)
    static let hatchingTakes = Duration.milliseconds(1750)
    /// A page opened for the first time gets this long to be built before it slides in.
    static let beforeNewTab = Duration.milliseconds(60)
    /// The keyboard waits until the page has arrived.
    static let beforeKeyboard = Duration.milliseconds(850)
    static let noteStays = Duration.seconds(6)
    static let noteStaysForVoiceOver = Duration.seconds(20)

    /// Content changing in place, like the next onboarding question.
    static let step = Animation.smooth(duration: Length.step)
    /// Cards expanding, rows appearing.
    static let card = Animation.smooth(duration: Length.card)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: Length.quick)
    /// Bars and rings filling from zero.
    static let fill = Animation.smooth(duration: Length.fill)
    /// The nest moving, turning and growing between two questions.
    static let onboarding = Animation.smooth(duration: 0.62)
    /// The ring drawn round a choice.
    static let draw = Animation.smooth(duration: 0.42)
    /// The feed sliding from one side to the other.
    static let handOver = Animation.smooth(duration: 0.5)
    /// A new piece carried up to its hour and pushed into the nest.
    static let weave = Animation.timingCurve(0.3, 0, 0.2, 1, duration: 1.15)
    /// The nest woven round from nothing.
    static let nest = Animation.timingCurve(0.45, 0, 0.25, 1, duration: 1.7)

    /// The movement, or a short fade under Reduce Motion.
    static func reduced(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.2) : animation
    }
}
