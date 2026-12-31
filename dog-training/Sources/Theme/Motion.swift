import SwiftUI

/// Every duration and curve in the app. Nothing here wobbles, breathes or simply fades: what stood here
/// leaves fast, what comes next follows, and the big changes come from Biscuit's own world (the bandana,
/// the walk through the house, the leash). Under Reduce Motion each of them has a short fade of its own.
enum Motion {
    /// A selection, a toggle, a tab or chip changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: a progress bar, the level bar.
    static let value = Animation.smooth(duration: 0.45)
    /// The timer digits once a second.
    static let tick = Animation.smooth(duration: 0.25)
    /// The clicker button pressing in and back.
    static let click = Animation.smooth(duration: 0.12)

    /// What stood here leaves fast, so old and new words never lie on top of each other.
    static let leave = Animation.easeIn(duration: 0.14)
    /// What comes next follows once the old has gone.
    static let arrive = Animation.smooth(duration: 0.36).delay(0.12)
    /// Rows and cards that open or make room.
    static let unfold = Animation.smooth(duration: 0.36)
    /// The pages of the tabs sliding past each other.
    static let tab = Animation.smooth(duration: 0.42)
    /// Bars that come up from the edge of the screen.
    static let drawer = Animation.smooth(duration: 0.4)
    /// The stage growing or shrinking over the words.
    static let stage = Animation.smooth(duration: 0.6)
    /// Biscuit trotting to the next place while the scene passes by.
    static let travel = Animation.timingCurve(0.45, 0, 0.25, 1, duration: 0.95)
    static let travelTakes = Duration.milliseconds(860)
    /// The small hop with which he takes a new pose.
    static let hop = Animation.smooth(duration: 0.16)
    static let hopTakes = Duration.milliseconds(150)

    /// The bandana pulled over the whole screen, and off again.
    static let clothComes = Animation.timingCurve(0.35, 0, 0.55, 1, duration: 0.8)
    static let clothGoes = Animation.timingCurve(0.45, 0, 0.65, 1, duration: 0.72)
    static let clothHolds = Duration.milliseconds(60)
    static let clothWarms = Duration.milliseconds(120)
    static let frame = Duration.milliseconds(34)
    /// A page opened for the first time gets this long to be built before it slides in.
    static let beforeNewTab = Duration.milliseconds(60)
    /// The keyboard waits until the page has arrived.
    static let beforeKeyboard = Duration.milliseconds(950)
    /// The same wait for a sheet, which is up sooner than a new onboarding page.
    static let sheetArrives = Duration.milliseconds(520)

    /// Biscuit's way along the plan from one stop to the next.
    static let trail = Animation.timingCurve(0.4, 0, 0.3, 1, duration: 1.9)
    static let trailTakes = Duration.milliseconds(1900)
    /// The same way past steps that are done already.
    static let trailPass = Animation.linear(duration: 1.25)
    static let trailPassTakes = Duration.milliseconds(1250)
    /// A treat flying into the bowl.
    static let toss = Animation.timingCurve(0.3, 0, 0.6, 1, duration: 0.62)
    /// Lines that draw themselves: a walk's route, the progress curve.
    static let draw = Animation.timingCurve(0.4, 0, 0.2, 1, duration: 1.6)
    /// The passport turning open on its spine, and its pages.
    static let turn = Animation.timingCurve(0.4, 0, 0.2, 1, duration: 0.85)
    /// The stamp coming down, and the ink it leaves.
    static let stamp = Animation.easeIn(duration: 0.22)

    /// Each line of the loader filling, in seconds.
    static let loaderLine: Double = 1.5

    /// The movement, or a short fade under Reduce Motion.
    static func reduced(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.2) : animation
    }
}
