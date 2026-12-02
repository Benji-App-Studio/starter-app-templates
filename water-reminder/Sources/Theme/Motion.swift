import SwiftUI

/// Sipwell's tempo: gentle, like water settling in a glass. One curve family (`smooth`, a spring with
/// zero overshoot) at 0.4 to 0.8 seconds; nothing springs past its mark.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.6)
    /// Content changing in place: the next onboarding question, the accessory's confirmation.
    static let step = Animation.smooth(duration: 0.45)
    /// Selection changes.
    static let quick = Animation.smooth(duration: 0.4)
    /// A finger on a button: answered at once, still with no overshoot.
    static let press = Animation.smooth(duration: 0.2)
    /// The water level rising or falling after a pour, an undo or a new goal.
    static let pour = Animation.smooth(duration: 0.8)
    /// The plan step's build moment: how long it shows before the plan is ready.
    static let buildPause: Duration = .milliseconds(1200)
    /// How long the accessory shows "Added 250 ml" with Undo before the cups come back.
    static let confirmation: Duration = .milliseconds(2500)
    /// The same with VoiceOver or Switch Control running, so Undo can be reached.
    static let confirmationAssistive: Duration = .seconds(10)

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .opacity.combined(with: .offset(y: 8)),
                removal: .opacity
            )
    }
}
