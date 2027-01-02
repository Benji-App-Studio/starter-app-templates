import SwiftUI

/// Where every point of the concertina is, for one width of the bellows. Pure maths, no drawing.
/// The bellows is an arch: the wider it opens, the more it bends over, as it does between two hands.
struct BellowsShape {
    static let folds = 7
    /// How high the instrument is, as a part of the width it may use.
    static let heightShare = 0.47
    /// A fold's inner crease lies this much closer to the middle than its outer edge.
    private static let crease = 0.86
    /// The corners of a six-sided body seen from the side, top to bottom.
    static let corners = [-1.0, -0.5, 0.5, 1.0]

    private let middle: CGPoint
    private let half: Double
    private let length: Double
    private let bend: Double
    let end: Double

    init(size: CGSize, level: Double) {
        let open = min(1.06, max(0, level))
        let width = min(size.width, size.height / 0.72)
        half = width * Self.heightShare / 2
        length = width * (0.135 + 0.475 * open)
        bend = 0.06 + 0.72 * open
        end = width * 0.085
        middle = CGPoint(x: size.width / 2, y: size.height / 2 + width * 0.018 * open)
    }

    /// Along: 0 is the left end of the bellows, 1 the right end; less than 0 and more than 1 lie on the
    /// wooden ends. Across: -1 is the top edge, 1 the bottom edge.
    func point(along: Double, across: Double) -> CGPoint {
        let radius = length / bend
        let inside = min(1, max(0, along))
        let angle = (inside - 0.5) * bend
        let straight = along < 0 ? along * length : along > 1 ? (along - 1) * length : 0
        let out = radius - across * half
        let drop = radius * (1 - cos(bend / 2)) / 2
        return CGPoint(x: middle.x + sin(angle) * out + cos(angle) * straight,
                       y: middle.y + radius - cos(angle) * out + sin(angle) * straight - drop)
    }

    /// A line across the bellows. Even lines are creases, odd lines are edges that stand out.
    func fold(_ line: Int, across: Double) -> CGPoint {
        let along = Double(line) / Double(Self.folds * 2)
        return point(along: along, across: across * (line.isMultiple(of: 2) ? Self.crease : 1))
    }

    /// A point on a wooden end. Out: 0 touches the bellows, 1 is the outer face.
    func wood(left: Bool, out: Double, across: Double) -> CGPoint {
        let part = out * end / length
        return point(along: left ? -part : 1 + part, across: across)
    }

    var footprint: CGRect {
        let left = wood(left: true, out: 1, across: 1), right = wood(left: false, out: 1, across: 1)
        return CGRect(x: left.x, y: max(left.y, right.y), width: right.x - left.x, height: half * 0.16)
    }
}
