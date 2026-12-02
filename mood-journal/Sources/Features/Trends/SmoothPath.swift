import SwiftUI

/// A soft line through points that never swings past them: a monotone cubic (Fritsch–Butland
/// tangents) drawn as Béziers. Between a great day and an awful one the line bends but stays inside
/// the two, so it never rises above Great or dips below Awful.
enum SmoothPath {
    static func path(through points: [CGPoint]) -> Path {
        var path = Path()
        guard let first = points.first, points.count > 1 else { return path }
        let count = points.count
        let slopes = (0..<(count - 1)).map { i -> CGFloat in
            let dx = points[i + 1].x - points[i].x
            return dx == 0 ? 0 : (points[i + 1].y - points[i].y) / dx
        }
        let tangents = (0..<count).map { i -> CGFloat in
            if i == 0 { return slopes[0] }
            if i == count - 1 { return slopes[count - 2] }
            let before = slopes[i - 1]
            let after = slopes[i]
            // A peak, a dip or a flat stretch: the line arrives level, so it cannot overshoot.
            guard before * after > 0 else { return 0 }
            return 2 / (1 / before + 1 / after)
        }
        path.move(to: first)
        for i in 0..<(count - 1) {
            let start = points[i]
            let end = points[i + 1]
            let third = (end.x - start.x) / 3
            path.addCurve(
                to: end,
                control1: CGPoint(x: start.x + third, y: start.y + tangents[i] * third),
                control2: CGPoint(x: end.x - third, y: end.y - tangents[i + 1] * third)
            )
        }
        return path
    }
}
