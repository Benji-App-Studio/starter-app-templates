import SwiftUI

/// Nightmix moves slowly: one ease-in-out family, long enough to feel like a room dimming.
/// Nothing overshoots; motion answers an action and settles.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.easeInOut(duration: 0.8)
    /// Content changing in place, like the next onboarding question or the hero's readout.
    static let step = Animation.easeInOut(duration: 0.65)
    /// The mesh taking on new hues when the mix or an answer changes.
    static let colorDuration: Double = 1.4
    static let color = Animation.easeInOut(duration: colorDuration)
    /// Selection and press feedback. Short, so a tap never feels late.
    static let quick = Animation.easeInOut(duration: 0.22)
    /// Levels and arcs following a value (volume, timer dial).
    static let level = Animation.easeInOut(duration: 0.35)
    /// The "your night" build on the last onboarding step: real levels rising, button waiting.
    static let buildSeconds = 1.2
    static let build = Animation.easeInOut(duration: buildSeconds)
    /// One full drift cycle of the mesh's points. Very slow, so it reads as breathing light.
    static let meshPeriod: Double = 28

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: 12)),
                removal: .opacity
            )
    }
}
