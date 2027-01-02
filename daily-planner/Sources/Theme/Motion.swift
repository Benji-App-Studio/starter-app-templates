import SwiftUI

/// The tempo of the app. Rope and cloth have weight: they swing once and come to rest.
enum Motion {
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// Content changing in place.
    static let step = Animation.smooth(duration: 0.32)
    /// A cloth folding twice.
    static let fold = Animation.timingCurve(0.45, 0.05, 0.4, 1, duration: 1)
    /// A cloth dropping onto the rope.
    static let drop = Animation.easeIn(duration: 0.34)
    /// The rope giving way under a weight and coming back.
    static let rope = Animation.spring(duration: 0.7, bounce: 0.45)
    /// The line being pulled over its wheels to another day.
    static let pull = Animation.smooth(duration: 0.55)
    /// The bed sheet that is pulled across between first run, plans and app.
    static let linen = Animation.smooth(duration: 0.75)
    /// Half of a fade when Reduce Motion is on: old out, then new in.
    static let still = Animation.easeInOut(duration: 0.18)
}
