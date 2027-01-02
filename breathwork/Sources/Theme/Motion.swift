import SwiftUI

/// The tempo of the app. Paper and leather have weight: they move, settle and stay.
enum Motion {
    /// Selection and press feedback.
    static let quick = Animation.smooth(duration: 0.18)
    /// Content changing in place.
    static let step = Animation.smooth(duration: 0.34)
    /// A page folding up flat before the next one unfolds.
    static let foldAway = Animation.easeIn(duration: 0.2)
    /// One panel unfolding. The panels of a page follow each other by `foldStagger`.
    static let unfold = Animation.spring(duration: 0.5, bounce: 0.18)
    static let foldStagger = 0.06
    /// New paper running over the folds.
    static let paper = Animation.smooth(duration: 0.8)
    /// The bellows drawn over the page, and opened again, with the instrument on its way.
    static let cover = Animation.easeInOut(duration: 0.36)
    static let coverTime = Duration.milliseconds(420)
    static let flight = Animation.smooth(duration: 0.62)
    static let flightTime = Duration.milliseconds(640)
    /// Half of a fade when Reduce Motion is on: old out, then new in.
    static let still = Animation.easeInOut(duration: 0.18)
    /// The bellows let go by a finger.
    static let release = Animation.spring(duration: 0.6, bounce: 0.3)
}
