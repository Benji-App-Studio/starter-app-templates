import SwiftUI

/// Setlog moves like a gym: things slide on like plates, land with weight and stay put. Nothing swells
/// and nothing bounces. Big changes happen behind the roller shutter. With Reduce Motion every movement
/// becomes a short fade.
enum Motion {
    // MARK: Pages
    /// The longest part of a page turn; the parts have their own times below.
    static let turn = Animation.smooth(duration: 0.55)
    /// A part of the new page sliding on. Later parts follow a moment behind.
    static func arrive(_ order: Int) -> Animation {
        .smooth(duration: 0.44).delay(0.05 + Double(min(order, 9)) * 0.035)
    }
    /// A part of the old page coming off: quicker than the new one goes on.
    static func leave(_ order: Int) -> Animation {
        .easeIn(duration: 0.19).delay(Double(min(order, 9)) * 0.012)
    }
    static func stillTurn(isArriving: Bool) -> Animation { isArriving ? fade.delay(0.15) : fade }
    /// One pane sliding past the other.
    static let pane = Animation.smooth(duration: 0.38)
    /// A full-screen panel coming down over a page, and going up.
    static let lower = Animation.timingCurve(0.5, 0, 0.75, 0.6, duration: 0.38)
    static let raise = Animation.easeIn(duration: 0.3)
    /// The shutter falls faster and faster until it hits the floor, and is pulled up evenly.
    static let shutterDown = Animation.timingCurve(0.45, 0, 0.8, 0.6, duration: 0.46)
    static let shutterUp = Animation.timingCurve(0.45, 0, 0.2, 1, duration: 0.62)
    static let shutterHolds = Duration.milliseconds(220)
    /// Time for one frame to reach the screen.
    static let frame = Duration.milliseconds(20)

    // MARK: Things in place
    /// Content changing in place: a set turning done, a section opening.
    static let step = Animation.smooth(duration: 0.28)
    /// Selection, press feedback, a stepper's value.
    static let quick = Animation.smooth(duration: 0.15)
    static let fade = Animation.linear(duration: 0.15)
    /// Bars and rings filling to a new value.
    static let fill = Animation.smooth(duration: 0.45)
    /// Charts and curves drawing in once.
    static let draw = Animation.easeInOut(duration: 1.2)
    /// Colour climbing up the body map.
    static let pump = Animation.smooth(duration: 1.3)
    /// Green running across a checked set, then the tick.
    static let sweep = Animation.smooth(duration: 0.34)
    static let tick = Animation.easeOut(duration: 0.22).delay(0.12)
    /// The rest dock coming up and dropping away.
    static let dockUp = Animation.smooth(duration: 0.34)
    static let dockDown = Animation.easeIn(duration: 0.24)
    /// A new crest falling in with its last spins, and the light that runs over it.
    static let crest = Animation.timingCurve(0.12, 0.7, 0.2, 1, duration: 1.15)
    static let shine = Animation.easeInOut(duration: 0.75)
    /// Tier pips and day dots lighting one after the other.
    static func light(_ order: Int) -> Animation { .easeOut(duration: 0.2).delay(Double(order) * 0.09) }
    /// The flame burning up from its foot.
    static let ignite = Animation.smooth(duration: 0.8)
    /// One slow turn of the light rays behind celebrations and the paywall.
    static let raysTurn = Animation.linear(duration: 40)
    /// How far the rays turn in one `raysTurn`.
    static let raysAngle: Double = 20
    /// A pressed card or option settles to this scale.
    static let pressScale: CGFloat = 0.97
    /// Seconds for confetti to drift down to rest.
    static let confettiFall: Double = 1.6

    // MARK: Waits
    /// The keyboard waits until the page has arrived.
    static let beforeKeyboard = Duration.milliseconds(600)
    /// Celebrations wait until the page has slid on.
    static let beforeMoment = Duration.milliseconds(420)
    /// The crest is down and the light can run over it.
    static let crestFalls = Duration.milliseconds(1_000)
    /// The App Store rating question waits until the workout cover is gone.
    static let beforeReview = Duration.milliseconds(1_200)
    /// The rest dock stays up this long after the clock reaches zero, showing "Go".
    static let restDoneHold = Duration.milliseconds(900)
    /// A screen leaves before its workout or routine is deleted, so nothing on screen reads a deleted model.
    static let deleteAfterLeaving = Duration.milliseconds(400)
    /// How long the workout cover waits for a just-started workout before closing as empty.
    static let coverSettle = Duration.milliseconds(400)
    /// The rest clock and bar redraw at this rate.
    static let clockFrame: Double = 1.0 / 30
    /// Pages that move on by themselves ("Welcome to Setlog") wait this long.
    static let autoAdvance = Duration.milliseconds(1600)
    /// The commit hold: press this long to load the bar.
    static let commitHold: Double = 2.4
    /// Each loader bar on "Setting everything up" takes this long.
    static let loaderBar: Double = 1.6
    /// The pause before a level bar fills on the progression page, so the gain is seen.
    static let xpFillDelay = Duration.milliseconds(700)
    /// The keyboard's Next waits this long after scrolling, so a row the lazy table had not built yet
    /// exists before it takes focus.
    static let focusHandoff = Duration.milliseconds(60)
    /// A rest that ended longer ago than this (the app was away) closes quietly, without "Go".
    static let restStale: TimeInterval = 3

    /// The curve to use, or a short fade when Reduce Motion is on.
    static func reduced(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? fade : animation
    }
}
