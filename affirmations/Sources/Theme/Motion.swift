import SwiftUI

/// One motion family: `.smooth` with no overshoot, 150–350 ms. Every animation in the app reads a
/// token here. With Reduce Motion on, movement turns into a crossfade and loops stop.
enum Motion {
    /// Root changes (onboarding, paywall, app) and onboarding steps.
    static let screen = Animation.smooth(duration: 0.35)
    /// A selection, a toggle, a chip or a tile changing state.
    static let quick = Animation.smooth(duration: 0.2)
    /// Press feedback on buttons and cards.
    static let press = Animation.smooth(duration: 0.15)
    /// A value moving: the favorite progress, the practice bar, the streak ring.
    static let value = Animation.smooth(duration: 0.35)
    /// The heart that blooms over a card when it is favorited.
    static let bloom = Animation.smooth(duration: 0.3)
    /// A toast or banner arriving and leaving.
    static let banner = Animation.smooth(duration: 0.3)
    /// How long a toast stays.
    static let bannerHold: Duration = .seconds(2.4)
    /// The pause after picking a single answer, so the mark is seen before the next step.
    static let answerHold: Duration = .milliseconds(320)
    /// How long each welcome quote stays before the next fades in.
    static let quoteHold: Duration = .seconds(3.6)
    /// When the paywall's close button fades in.
    static let closeDelay: Duration = .seconds(3)
    /// One slow breath of the welcome art: the screen's single idle motion.
    static let breath: Double = 3.4
    /// How far new content rises while it fades in.
    static let rise: CGFloat = 12

    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: rise)), removal: .opacity)
    }

    static func bannerTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -rise))
    }

    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}

/// A press response: a slight dim and scale-down, no spring overshoot.
struct PressStyle: ButtonStyle {
    var scale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(Motion.press, value: configuration.isPressed)
    }
}
