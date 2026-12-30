import SwiftUI

/// One easing family (`.smooth`, which never overshoots) and a few durations. New things are
/// uncovered, not switched on: words write themselves in (`InkTransition`), parts arrive one after
/// another (`reveal`), one picture melts into the next (`MeltTransition`), a page opens from the
/// thing you tapped (`zoomSource`) and the whole app changes behind a rising tide (`TideCurtain`).
/// The breathing water is the only thing that keeps moving. Under Reduce Motion all of it is a fade.
enum Motion {
    /// An onboarding step or a test question replacing the last one.
    static let step = Animation.smooth(duration: 0.4)
    /// Selection, press and toggle feedback.
    static let quick = Animation.smooth(duration: 0.22)
    /// A card leaving after a swipe, a sheet-like panel arriving.
    static let card = Animation.smooth(duration: 0.35)
    /// One picture melting into the next, and the mood's colour spreading.
    static let melt = Animation.smooth(duration: 0.55)
    /// Bars and rings filling once when a chart appears.
    static let fill = Animation.smooth(duration: 0.8)
    /// The streak and a new plant arriving.
    static let celebrate = Animation.smooth(duration: 0.9)
    /// The water settling before a session, after a pause and at the end.
    static let settle = Animation.smooth(duration: 1.8)
    /// The keyboard waits until a new page has arrived.
    static let beforeKeyboard = Duration.milliseconds(850)
    /// How long a toast stays.
    static let toastHold = Duration.seconds(2)
    /// The passcode screen leaving, in its own window.
    static let lockFade = 0.25
    /// The tide over the whole screen: up to cover it, then on and away, a little slower.
    static let tide = 0.62
    static let ebb = 0.8
    /// The app's pages are built behind the paywall: when it has arrived, and for this long.
    static let beforeBuilding = Duration.seconds(1.6)
    static let building = Duration.seconds(0.5)
    /// The streak page: the count rolls, then the page settles. The week's checks follow one by one.
    static let beforeRoll = Duration.milliseconds(650)
    static let beforeSettling = Duration.seconds(2)
    static let checkLead = 0.45
    static let checkStagger = 0.13
    static let checkDraw = 0.16
    /// The old plant is seen, and its words are written, before the new one grows.
    static let beforeGrowing = Duration.milliseconds(1300)
    /// One phase of a breath, as long as the pattern asks. Even at both ends, as a breath is.
    static func breath(_ seconds: Int) -> Animation { .easeInOut(duration: Double(seconds)) }

    /// How far a part rises as it arrives, how soft it starts, and the wait between two parts.
    static let rise: CGFloat = 26
    static let haze: CGFloat = 10
    static let stagger = 0.07
    /// An old page goes faster than the new one comes.
    static let leave = Animation.easeIn(duration: 0.18)
    /// New parts wait until the old page has left.
    static let lead = 0.1

    /// Time to write a line of text: longer lines take a little longer, never slow.
    static func ink(_ characters: Int) -> Double { min(0.55 + Double(characters) * 0.012, 1.3) }

    /// Reduce Motion gets a short fade in place of a movement, never a cut.
    static func respecting(_ reduceMotion: Bool, _ animation: Animation) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.25) : animation
    }
}
