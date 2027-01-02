import SwiftUI

/// Where everything on the windowsill stands. Worked out from the size of the scene and the place that the words need.
struct SillLayout: Equatable {
    let size: CGSize
    /// The words end here; the flower stays under them.
    let top: CGFloat

    /// The back edge of the sill. Pot and Posy stand a little in front of it.
    var sill: CGFloat { size.height - 34 }
    var foot: CGFloat { sill + 12 }
    private var room: CGFloat { max(110, sill - top) }
    var pot: CGSize {
        let height = min(96, max(54, room * 0.20))
        return CGSize(width: height * 1.16, height: height)
    }
    var radius: CGFloat { min(size.width * 0.425, max(40, (room + 12 - pot.height - 30) / 2)) }
    var center: CGPoint { CGPoint(x: size.width / 2, y: top + radius + max(0, (soil.y - 26 - top - radius * 2) * 0.42)) }
    var soil: CGPoint { CGPoint(x: size.width / 2, y: foot - pot.height * 0.93) }

    /// The least height at which the flower is still large enough to be used.
    static func height(wanted: CGFloat, top: CGFloat, width: CGFloat) -> CGFloat { max(wanted, top + min(width * 0.66, 246) + 122) }
}
