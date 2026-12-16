import SwiftUI

/// Setlog moves like a friendly game: critically damped springs (no overshoot) between 0.15 and
/// 0.45 s, with one longer, linear motion for things that show time (rest bar, loader bars, the
/// commit hold). Every motion has a Reduce Motion fallback, usually a crossfade.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.3)
    /// Content changing in place: the next onboarding page, a set turning done, a row tint.
    static let step = Animation.smooth(duration: 0.28)
    /// Selection, press feedback, a stepper's value.
    static let quick = Animation.smooth(duration: 0.15)
    /// The PR badge fading in over the set number.
    static let badge = Animation.smooth(duration: 0.22)
    /// The rest panel arriving and leaving, sheets of content settling.
    static let panel = Animation.smooth(duration: 0.25)
    /// Bars and rings filling to a new value.
    static let fill = Animation.smooth(duration: 0.45)
    /// Charts and curves drawing in once.
    static let draw = Animation.easeInOut(duration: 1.2)
    /// The mascot's slow idle breath.
    static let breathe = Animation.easeInOut(duration: 2.4)
    /// How much the idle mascot grows at the top of a breath.
    static let breatheScale: CGFloat = 1.025
    /// One slow turn of the light rays behind celebrations and the paywall.
    static let raysTurn = Animation.linear(duration: 40)
    /// How far the rays turn in one `raysTurn`.
    static let raysAngle: Double = 20
    /// A pressed card or option settles to this scale.
    static let pressScale: CGFloat = 0.97

    /// The rest panel stays up this long after the clock reaches zero, showing "Go".
    static let restDoneHold = Duration.milliseconds(900)
    /// A screen leaves before its workout or routine is deleted, so nothing on screen reads a deleted model.
    static let deleteAfterLeaving = Duration.milliseconds(400)
    /// How long the workout cover waits for a just-started workout before closing as empty.
    static let coverSettle = Duration.milliseconds(400)
    /// The rest clock and bar redraw at this rate.
    static let clockFrame: Double = 1.0 / 30
    /// The onboarding plan build: two rows checked over 1.2 s while the routines are written.
    static let planBuildInterval = Duration.milliseconds(600)
    /// Pages that move on by themselves ("Welcome to Setlog") wait this long.
    static let autoAdvance = Duration.milliseconds(1600)
    /// The commit hold: press this long to commit.
    static let commitHold: Double = 2.4
    /// Each loader bar on "Setting everything up" takes this long.
    static let loaderBar: Double = 1.6

    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12
    /// A crest or flame arriving: a springy pop that settles once.
    static let reveal = Animation.spring(response: 0.55, dampingFraction: 0.62)
    /// Seconds for confetti to drift down to rest.
    static let confettiFall: Double = 1.6
    /// The pause before a level bar fills on the progression page, so the gain is seen.
    static let xpFillDelay = Duration.milliseconds(450)
    /// The keyboard's Next waits this long after scrolling, so a row the lazy table had not built yet
    /// exists before it takes focus.
    static let focusHandoff = Duration.milliseconds(60)
    /// A rest that ended longer ago than this (the app was away) closes quietly, without "Go".
    static let restStale: TimeInterval = 3

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    /// The rest panel comes up from the bottom edge; under Reduce Motion it only fades.
    static func panelTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity)
    }
}
