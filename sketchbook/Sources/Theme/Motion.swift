import SwiftUI

/// One easing family and three durations for the whole app. No overshoot: motion answers an action
/// and settles, it never wobbles.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.45)
    /// Content changing in place, like the next onboarding question.
    static let step = Animation.smooth(duration: 0.34)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// A page sliding in while drawing.
    static let page = Animation.smooth(duration: 0.32)

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: 10)),
                removal: .opacity
            )
    }
}

/// A press response: a slight dim and scale-down, no spring overshoot.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
