import SwiftUI

/// Setlog is the fastest of the templates: one smooth (critically damped) family between 0.15 and
/// 0.22 s, no bounce anywhere, nothing that pops or scales. Two things run linearly because they show
/// time: the rest bar draining and the onboarding plan build.
enum Motion {
    /// Root changes: onboarding to paywall to app.
    static let screen = Animation.smooth(duration: 0.22)
    /// Content changing in place: the next onboarding question, a set turning done, a row tint.
    static let step = Animation.smooth(duration: 0.2)
    /// Selection, press feedback, a stepper's value.
    static let quick = Animation.smooth(duration: 0.15)
    /// The PR badge fading in over the set number.
    static let badge = Animation.smooth(duration: 0.22)
    /// The rest panel arriving and leaving, the chart bars settling.
    static let panel = Animation.smooth(duration: 0.22)

    /// The rest panel stays up this long after the clock reaches zero, showing "Go".
    static let restDoneHold = Duration.milliseconds(900)
    /// A screen leaves before its workout or routine is deleted, so nothing on screen reads a deleted model.
    static let deleteAfterLeaving = Duration.milliseconds(400)
    /// How long the workout cover waits for a just-started workout before closing as empty.
    static let coverSettle = Duration.milliseconds(400)
    /// The rest clock and bar redraw at this rate.
    static let clockFrame: Double = 1.0 / 30
    /// The onboarding plan build: two rows checked over 1.2 s while the routines are written.
    static let planBuildInterval = Duration.milliseconds(600)

    /// New content rises a few points as it fades in; old content only fades, so nothing slides across.
    static func stepTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: 8)), removal: .opacity)
    }

    /// The rest panel comes up from the bottom edge; under Reduce Motion it only fades.
    static func panelTransition(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity)
    }
}
