import SwiftUI

/// Grainbox moves like a camera and a lab. Pages advance like film, the whole app changes behind
/// aperture blades, a filter slides over a picture, a new print develops. Nothing bounces, swells or
/// loops. With Reduce Motion every movement becomes a short fade.
enum Motion {
    // MARK: Film
    /// One frame of film wound on: the next onboarding or paywall page.
    static let advance = Animation.timingCurve(0.45, 0.05, 0.15, 1, duration: 0.55)
    /// The editor's tool panels, a shorter wind.
    static let panel = Animation.smooth(duration: 0.32)
    /// The black bar between two frames.
    static let frameGap: CGFloat = 36

    // MARK: Blades
    /// The blades that cover a change of the whole app.
    static let bladesClose = Animation.easeIn(duration: 0.42)
    static let bladesOpen = Animation.smooth(duration: 0.62)
    /// The new screen is built while the blades are closed.
    static let bladesHold: Duration = .milliseconds(200)
    static let bladesLongestHold: Duration = .milliseconds(2_500)
    /// The same blades in the viewfinder, at the speed of a shutter.
    static let shutterClose = Animation.easeIn(duration: 0.09)
    static let shutterOpen = Animation.easeOut(duration: 0.24)

    // MARK: Pictures
    /// A filter sliding over a picture, or back off it.
    static let filter = Animation.smooth(duration: 0.7)
    static let filterQuick = Animation.smooth(duration: 0.34)
    /// A new print: blank paper, then pale shapes, then the full picture.
    static let develop = Animation.easeInOut(duration: 1.5)
    /// A sample picture that has just been drawn.
    static let appear = Animation.smooth(duration: 0.35)
    /// A print coming out of the camera, and going to the last-print button.
    static let eject = Animation.smooth(duration: 0.6)
    static let file = Animation.smooth(duration: 0.45)
    static let ejectTime: Duration = .milliseconds(1_900)
    static let fileTime: Duration = .milliseconds(460)
    /// A deleted print falling off the sheet.
    static let drop = Animation.easeIn(duration: 0.28)
    /// The others make room before the dropped prints come back.
    static let returnTime = Duration.milliseconds(120)

    // MARK: Things in place
    /// Another tab: both pages are wound along the strip in the order of the tab bar.
    static let tab = Animation.timingCurve(0.3, 0.1, 0.15, 1, duration: 0.45)
    /// Something that slides out of its own edge: the dock, the ruler, a message.
    static let drawer = Animation.smooth(duration: 0.36)
    /// Two drawers on one edge: the first is shut before the second opens.
    static let drawerOut = Animation.easeIn(duration: 0.18)
    static let drawerIn = Animation.smooth(duration: 0.32).delay(0.16)
    /// Content that makes room: a new shape, a row that opens.
    static let step = Animation.smooth(duration: 0.32)
    /// Selection and press feedback; the lit shelf sliding under a new choice.
    static let quick = Animation.smooth(duration: 0.22)
    static let fade = Animation.linear(duration: 0.15)
    /// Words that change in place: the old ones are gone before the new ones come.
    static let wordsOut = Animation.easeIn(duration: 0.12)
    static let wordsIn = Animation.smooth(duration: 0.3).delay(0.14)

    // MARK: Waits
    /// The keyboard waits until its card has arrived.
    static let beforeKeyboard: Duration = .milliseconds(450)
    /// One sheet has gone before the next one opens, and a page before its row is deleted.
    static let betweenSheets: Duration = .milliseconds(450)
    /// The first build of a tab's page, beside the screen.
    static let beforeNewTab: Duration = .milliseconds(30)
    static let toastTime: Duration = .seconds(2)

    /// The curve to use, or a short fade when Reduce Motion is on.
    static func reduced(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? fade : animation
    }

    /// Makes the change and returns when its movement has ended on screen, not when it should have.
    static func play(_ animation: Animation, _ change: () -> Void) async {
        await withCheckedContinuation { continuation in
            withAnimation(animation, change) { continuation.resume() }
        }
    }
}
