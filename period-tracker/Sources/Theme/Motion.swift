import SwiftUI

/// The tempo of the whole app. Nothing blinks in or out: things grow, slide or turn.
enum Motion {
    static let press = Animation.smooth(duration: 0.16)
    static let quick = Animation.smooth(duration: 0.28)
    static let arrive = Animation.smooth(duration: 0.55)
    static let slide = Animation.smooth(duration: 0.5)
    /// A petal that unfolds.
    static let unfold = Animation.timingCurve(0.3, 0, 0.15, 1, duration: 1.5)
    /// Petals that let go: slow at first, then they drop.
    static let fall = Animation.linear(duration: 2.6)
    static let grow = Animation.timingCurve(0.35, 0, 0.2, 1, duration: 1.3)
}
