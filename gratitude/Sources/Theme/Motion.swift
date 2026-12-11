import SwiftUI

/// One motion family: `.smooth` with no overshoot, 150–350 ms. Every animation reads a token here.
/// With Reduce Motion on, movement becomes a crossfade and loops stop.
enum Motion {
    /// Root changes (onboarding, paywall, app) and onboarding steps.
    static let screen = Animation.smooth(duration: 0.35)
    /// A selection, a toggle, a chip or a tile changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: progress bars, streak numbers, challenge progress.
    static let value = Animation.smooth(duration: 0.35)
    /// Lists gaining or losing a row.
    static let list = Animation.smooth(duration: 0.3)
    /// A toast arriving and leaving.
    static let banner = Animation.smooth(duration: 0.3)
    static let bannerHold: Duration = .seconds(2.4)
    /// The pause after a single-choice answer so the mark is seen before the next step.
    static let answerHold: Duration = .milliseconds(320)
    /// How long the launch quote stays.
    static let quoteHold: Duration = .seconds(2.2)
    /// When the paywall's close button fades in after onboarding.
    static let closeDelay: Duration = .seconds(2.5)
    /// One slow breath of idle art (welcome cloud, empty-state mascot).
    static let breath: Double = 3.2
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12
    /// The gap between items that arrive one after another.
    static let stagger: Double = 0.08
    /// Each slide of the affirmation player and the vision reel fades over this long.
    static let slideFade = Animation.smooth(duration: 0.6)
    /// The slow push-in on vision reel photos.
    static let kenBurns: Double = 4

    /// The idle loop on welcome and empty-state art: one slow breath, back and forth.
    static let breathing = Animation.smooth(duration: breath).repeatForever(autoreverses: true)
    /// The vision reel's slow push-in on each photo.
    static let drift = Animation.smooth(duration: kenBurns)

    /// A clock, not a gesture: the player's segment bar fills at a constant rate.
    static func timer(_ seconds: Double) -> Animation {
        .linear(duration: seconds)
    }

    static func staggered(_ index: Int) -> Animation {
        .smooth(duration: 0.3).delay(stagger * Double(index))
    }

    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    static func bannerTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -rise))
    }

    /// Rows and cards entering a list.
    static func rowTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.96, anchor: .top))
    }
}
