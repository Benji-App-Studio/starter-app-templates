import SwiftUI

/// The app moves like its sky: pages are carried by the wind, big changes happen behind cloud, light
/// comes and goes with the sun. Nothing bounces and nothing swells. With Reduce Motion every movement
/// becomes a short fade.
enum Motion {
    // MARK: Pages
    /// The longest part of a page turn; the parts have their own times below.
    static let turn = Animation.smooth(duration: 0.6)
    /// A part of the new page coming in. Later parts follow a moment behind.
    static func arrive(_ order: Int) -> Animation {
        .smooth(duration: 0.5).delay(0.05 + Double(min(order, 9)) * 0.032)
    }
    /// A part of the old page leaving: quicker than the new one comes.
    static func leave(_ order: Int) -> Animation {
        .easeIn(duration: 0.2).delay(Double(min(order, 9)) * 0.012)
    }
    /// The same under Reduce Motion: the old page fades out before the new one fades in, so their words
    /// never lie over each other.
    static func stillTurn(isArriving: Bool) -> Animation { isArriving ? fade.delay(0.15) : fade }
    /// A flow or a trophy riding in on clouds, and out again.
    static let rise = Animation.smooth(duration: 0.55)
    static let sink = Animation.smooth(duration: 0.42)
    /// One tab sliding past the other.
    static let tab = Animation.smooth(duration: 0.42)
    /// How long the cloud bank takes to close and to part.
    static let bankClose = Animation.easeInOut(duration: 0.62)
    static let bankPart = Animation.easeInOut(duration: 0.78)
    static let bankCloses: Duration = .milliseconds(660)
    static let bankHolds: Duration = .milliseconds(380)
    static let bankParts: Duration = .milliseconds(800)

    // MARK: Things in place
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// Bars filling, numbers settling, rows opening.
    static let fill = Animation.smooth(duration: 0.35)
    /// The sky answering: clouds that gather or part.
    static let sky = Animation.smooth(duration: 1.1)
    /// The clouds that part when Progress opens or a trophy is won.
    static let clearing = Animation.smooth(duration: 1.7)
    /// The avatar on its way to the next flag.
    static let walk = Animation.smooth(duration: 1.4).delay(0.35)
    /// Something small that comes up in place.
    static let reveal = Animation.smooth(duration: 0.55)
    static let fade = Animation.linear(duration: 0.15)

    // MARK: Waits
    /// The plan loader's bar fills over most of its time, then the page moves on by itself.
    static let loaderFill = Animation.smooth(duration: 2.2)
    static let loaderDuration: Duration = .milliseconds(2_400)
    /// The keyboard waits until the page has arrived.
    static let beforeKeyboard: Duration = .milliseconds(650)
    /// A trophy waits until the flow that won it is gone.
    static let beforeMoment: Duration = .milliseconds(480)
    /// The page has ridden in before its clouds part and the trophy comes up. Then come the words, and
    /// last the points count.
    static let beforeClearing: Duration = .milliseconds(260)
    static let beforeWords: Duration = .milliseconds(980)
    static let beforePoints: Duration = .milliseconds(450)
    /// The Diary is back on its list before a row leaves it.
    static let beforeDelete: Duration = .milliseconds(450)
    /// Drawing a picture to share would stutter during a movement.
    static let beforePicture: Duration = .milliseconds(2_000)
    /// A breathing session starts once its page has arrived.
    static let beforeBreath: Duration = .milliseconds(900)
    /// How long Undo stays after "I smoked" restarts the counter.
    static let undoWindow: Duration = .seconds(8)
    static let undoWindowAssistive: Duration = .seconds(20)

    /// The curve to use, or a short fade when Reduce Motion is on.
    static func reduced(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? fade : animation
    }
}
