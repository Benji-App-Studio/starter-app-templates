import SwiftUI

/// The tempo is steady: one smooth curve family around 0.35 s, no bounce anywhere.
/// Motion answers an action and settles.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.45)
    /// Content changing in place: the next onboarding question, a craving stage.
    static let step = Animation.smooth(duration: 0.35)
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.2)
    /// A digit rolling to its next value once a second.
    static let tick = Animation.smooth(duration: 0.35)
    /// The ring and the trail filling toward a new value.
    static let fill = Animation.smooth(duration: 0.6)
    /// The plan step: the counter preview runs to 30 days while the ring fills.
    static let build = Animation.smooth(duration: 1.2)
    static let buildDuration: Duration = .milliseconds(1_200)
    /// Hold to reset: the fill tracks the finger at a constant pace.
    static let holdDuration: Double = 1.2
    /// Slack when telling a completed hold from an early release.
    static let holdTolerance: Double = 0.1
    /// How long "Keep holding" stays after an early release.
    static let holdNudge: Duration = .seconds(2)
    /// A sheet's closing slide, waited out before VoiceOver focus moves to what it left behind.
    static let sheetSettle: Duration = .milliseconds(600)
    /// How long Undo stays after a restart, and longer when VoiceOver or Switch Control is on.
    static let undoWindow: Duration = .seconds(8)
    static let undoWindowAssistive: Duration = .seconds(20)

    /// New content rises 12 pt as it fades in; old content only fades. Plain crossfade under Reduce Motion.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: 12)), removal: .opacity)
    }

    /// The breathing circle eases through each phase over the phase's own length.
    static func breath(seconds: Int) -> Animation {
        .easeInOut(duration: Double(seconds))
    }
}
