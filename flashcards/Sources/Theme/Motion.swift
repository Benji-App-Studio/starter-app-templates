import SwiftUI

/// Recallo moves like cards on a table: they are dealt, lifted, turned over and squared up. Nothing
/// swells and nothing bounces. Whole-app changes happen behind dealt cards. With Reduce Motion every
/// movement becomes a short fade.
enum Motion {
    // MARK: Things in place
    /// Selection, press feedback and toggles.
    static let quick = Animation.smooth(duration: 0.18)
    /// Content changing in place: rows moving up, a section opening.
    static let step = Animation.smooth(duration: 0.3)
    static let fade = Animation.linear(duration: 0.15)
    /// Progress bars, ticks and rings filling.
    static let fill = Animation.smooth(duration: 0.5)
    /// Curves drawing in once.
    static let draw = Animation.easeInOut(duration: 1.1)

    // MARK: Cards
    /// A card turning over: it leaves quickly and lands softly.
    static let turn = Animation.timingCurve(0.35, 0.05, 0.2, 1, duration: 0.52)
    /// A card dealt to the table. Later cards follow a moment behind.
    static func deal(_ order: Int) -> Animation {
        .timingCurve(0.16, 0.84, 0.3, 1, duration: 0.5).delay(Double(order) * 0.075)
    }
    /// Cards dropped into their box, one after another, and the paper band pulled around it.
    static func drop(_ order: Int) -> Animation {
        .timingCurve(0.45, 0, 0.45, 1, duration: 0.46).delay(Double(order) * 0.13)
    }
    /// The coming week's cards falling on their stacks, day by day.
    static func stack(day: Int, layer: Int) -> Animation {
        .timingCurve(0.3, 0.2, 0.3, 1, duration: 0.34).delay(Double(day) * 0.05 + Double(layer) * 0.035)
    }
    static let band = Animation.timingCurve(0.3, 0.1, 0.2, 1, duration: 0.4)
    static let beforeBand = Duration.milliseconds(740)
    /// The rest of the stack moving up when the top card goes.
    static let moveUp = Animation.smooth(duration: 0.34)
    /// A card let go before it was thrown.
    static let settle = Animation.smooth(duration: 0.28)
    /// "Got it": the card flies to the learned pile.
    static let toPile = Animation.timingCurve(0.45, 0.02, 0.35, 1, duration: 0.5)
    static let toPileAcross = Animation.timingCurve(0.2, 0.3, 0.5, 1, duration: 0.5)
    /// Undo: the card comes back off the pile.
    static let fromPile = Animation.timingCurve(0.2, 0.7, 0.2, 1, duration: 0.46)
    /// "Not quite": the card is drawn out to the side, then slid under the stack.
    static let drawOut = Animation.timingCurve(0.3, 0.1, 0.3, 1, duration: 0.24)
    static let slideUnder = Animation.smooth(duration: 0.34)
    /// The ink stamp coming down on a card.
    static let stamp = Animation.timingCurve(0.5, 0, 0.9, 0.5, duration: 0.13)

    // MARK: Pages
    /// The top page of the onboarding stack lifted off to the side, and put back.
    static let lift = Animation.timingCurve(0.45, 0.02, 0.3, 1, duration: 0.5)
    /// The cards coming up out of the box on the first page.
    static let outOfBox = Animation.timingCurve(0.25, 0.1, 0.2, 1, duration: 1.1)
    /// The finish and the streak coming up over the page before.
    static let rise = Animation.timingCurve(0.25, 0.7, 0.2, 1, duration: 0.55)
    /// Another tab: the pages slide side by side in the order of the tab bar.
    static let tab = Animation.timingCurve(0.3, 0.1, 0.15, 1, duration: 0.45)
    /// Buttons and panels coming up from their edge, and dropping away.
    static let panelUp = Animation.smooth(duration: 0.36)
    static let panelDown = Animation.easeIn(duration: 0.18)
    /// The table changing color when the next card is from another deck.
    static let table = Animation.easeInOut(duration: 0.45)
    /// A calendar leaf torn off and falling.
    static let tear = Animation.timingCurve(0.5, 0, 0.8, 0.5, duration: 0.42)
    static let betweenLeaves = Duration.milliseconds(360)
    /// The flame rising on the calendar.
    static let light = Animation.timingCurve(0.3, 0.1, 0.25, 1, duration: 0.55)

    // MARK: The big switch
    /// Cards covering the screen, one after another, then swept off it. Each card has its own curve.
    static let cover = Animation.linear(duration: 0.8)
    static let sweep = Animation.linear(duration: 0.62)
    static let coverHolds = Duration.milliseconds(200)
    /// Time for one frame to reach the screen.
    static let frame = Duration.milliseconds(20)

    // MARK: Waits
    /// A page leaves before its deck or card is deleted, so nothing on screen reads a deleted model.
    static let deleteAfterLeaving = Duration.milliseconds(450)
    /// The stamp is read before a card graded with a button flies off.
    static let stampHolds = Duration.milliseconds(170)
    /// The answer to a question is seen before the page turns.
    static let beforeNextPage = Duration.milliseconds(260)
    /// The keyboard waits until the page or sheet has arrived.
    static let beforeKeyboard = Duration.milliseconds(600)
    /// The keyboard leaves when the graded card lies on the pile.
    static let beforeKeyboardLeaves = Duration.milliseconds(480)
    /// The first build of a tab's page, beside the screen.
    static let beforeNewTab = Duration.milliseconds(30)
    /// The first card is seen from the front before it turns.
    static let beforeTurn = Duration.milliseconds(520)
    static let afterLastCard = Duration.milliseconds(190)
    /// The lines of the last onboarding page, and the look at the packed box.
    static let betweenLines = Duration.milliseconds(560)
    static let beforeOpening = Duration.milliseconds(900)
    /// Celebrations wait until their page has arrived.
    static let beforeMoment = Duration.milliseconds(380)
    /// The last card reaches the pile before the finish page comes.
    static let beforeFinish = Duration.milliseconds(560)
    /// The same with typing on: the keyboard goes after the card.
    static let beforeFinishTyping = Duration.milliseconds(860)
    /// How long the keyboard takes to slide away.
    static let keyboardSlides = Duration.milliseconds(320)
    /// The App Store rating question waits until the person is back on Home.
    static let beforeReview = Duration.milliseconds(1_200)

    /// How much a pressed control shrinks.
    static let pressScale: CGFloat = 0.97

    /// The curve to use, or a short fade when Reduce Motion is on.
    static func reduced(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? fade : animation
    }
}
