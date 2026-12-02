import SwiftUI

/// A watercolour dab: a soft, slightly uneven round, like a drop of paint on paper. The unevenness
/// comes from `seed` (a day's number), so the same day always has the same dab and no two days in a
/// row look stamped.
nonisolated struct DabShape: Shape {
    var seed: Int

    /// How many points the outline passes through, and how far each may stray from a circle.
    private static let points = 8
    private static let wobble = 0.08

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2 * (1 - Self.wobble)
        let outline = (0..<Self.points).map { index in
            let angle = Double(index) / Double(Self.points) * 2 * .pi
            let reach = radius * (1 + Self.wobble * (2 * noise(index) - 1))
            return CGPoint(x: center.x + cos(angle) * reach, y: center.y + sin(angle) * reach)
        }
        return closedCurve(through: outline)
    }

    /// A repeatable value from 0 to 1 for one point of this dab.
    private func noise(_ index: Int) -> Double {
        let value = sin(Double(seed) * 12.9898 + Double(index) * 78.233) * 43_758.5453
        return value - value.rounded(.down)
    }

    /// Catmull-Rom through the points, closed, so the outline has no corners.
    private func closedCurve(through points: [CGPoint]) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        let count = points.count
        path.move(to: first)
        for i in 0..<count {
            let p0 = points[(i - 1 + count) % count]
            let p1 = points[i]
            let p2 = points[(i + 1) % count]
            let p3 = points[(i + 2) % count]
            path.addCurve(
                to: p2,
                control1: CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6),
                control2: CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
            )
        }
        path.closeSubpath()
        return path
    }
}
