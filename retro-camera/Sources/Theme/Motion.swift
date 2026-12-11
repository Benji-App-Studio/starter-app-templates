import SwiftUI

/// One easing family (`.smooth`, no overshoot) and a calm darkroom tempo. Motion answers an action and
/// settles. Under Reduce Motion, movement becomes a crossfade and the develop fade is instant.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.35)
    /// Content changing in place: the next onboarding step, a tool panel.
    static let step = Animation.smooth(duration: 0.32)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// A new print appears the way a photo develops: from blank paper to the picture. The one
    /// motion longer than 350 ms, on purpose: it is the app's signature.
    static let develop = Animation.smooth(duration: 0.6)
    /// The shutter's blink over the viewfinder.
    static let shutter = Animation.easeOut(duration: 0.25)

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
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
