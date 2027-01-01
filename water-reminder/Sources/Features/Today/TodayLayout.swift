import SwiftUI

/// Where things stand on Today: the heights of an empty and a full glass, worked out from the screen, so the number,
/// the friend and the cups always have room.
struct TodayLayout: Equatable {
    let height: CGFloat
    let safeTop: CGFloat
    let safeBottom: CGFloat
    /// The measured height of the words at the top and of the shelf with the tab bar.
    var words: CGFloat = 150
    var shelf: CGFloat = 190

    /// A phone with a home button has no free space below: the tab bar needs its own.
    var barLift: CGFloat { safeBottom > 0 ? 0 : Theme.Spacing.sm }

    var emptyTop: CGFloat { height - safeBottom - shelf - 24 }
    var fullTop: CGFloat { min(safeTop + words + 18, emptyTop - 90) }

    /// The height for a part of the goal. A full glass stays full: what comes on top only makes a wave.
    func top(for share: Double) -> CGFloat {
        emptyTop + (fullTop - emptyTop) * min(1, max(0, share))
    }

    var friendHeight: CGFloat { min(212, max(110, (emptyTop - fullTop) * 0.58)) }
}
