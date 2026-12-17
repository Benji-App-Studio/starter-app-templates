import SwiftUI

/// One motion family: `.smooth` with no overshoot, 150–350 ms for interface changes. The squeeze
/// and release of the pulse are the exception: they last as long as the hold itself. With Reduce
/// Motion on, movement turns into a crossfade and loops stop.
enum Motion {
    /// Root changes (onboarding, paywall, app) and onboarding steps.
    static let screen = Animation.smooth(duration: 0.35)
    /// A selection, a toggle, a chip or a plan card changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: a progress bar, a ring, a level bar.
    static let value = Animation.smooth(duration: 0.35)
    /// Digits changing once a second.
    static let tick = Animation.smooth(duration: 0.25)
    /// Charts, rings and the before/after bars drawing in once.
    static let draw = Animation.smooth(duration: 0.8)
    /// The idle breath of the emblem on the welcome page, one way; it reverses.
    static let breath = Animation.smooth(duration: 2.6)
    static let breathScale: CGFloat = 1.03
    /// How far, in degrees, the reminder bell swings either side while it rings.
    static let bellSwing: Double = 6
    /// How long a picked single-choice answer stays lit before the quiz moves on.
    static let answerHold: Duration = .milliseconds(320)
    /// Each line of the plan loader filling, in seconds.
    static let loaderLine: Double = 2.2
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12
    /// The pulse at rest and fully squeezed.
    static let pulseRest: CGFloat = 1
    static let pulseSqueezed: CGFloat = 0.62
    /// The longest the pulse takes to close or open, whatever the hold length.
    static let pulseTravel: Double = 1.2
    /// Time passing: the player's overall bar moves at the clock's own pace.
    static let clock = Animation.linear(duration: 1)
    /// How long before a chart or the before/after bars start drawing, so the page settles first.
    static let drawDelay: Double = 0.25
    /// The soft paywall's X waits this long before it fades in.
    static let closeDelay: Duration = .seconds(1.5)
    /// The plan loader rests on 100% this long before the result.
    static let loaderHold: Duration = .milliseconds(600)
    /// Where arriving art starts before it settles to full size.
    static let arrivalScale: CGFloat = 0.96

    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    /// Player phases move sideways; with Reduce Motion they crossfade.
    static func pageTransition(reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        return .asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                           removal: .move(edge: .leading).combined(with: .opacity))
    }

    /// The pulse closing for a squeeze or opening for a release, never longer than the phase.
    static func pulse(seconds: Int) -> Animation {
        .smooth(duration: min(pulseTravel, Double(seconds) * 0.6))
    }

    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}
