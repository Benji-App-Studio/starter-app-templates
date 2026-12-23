import SwiftUI

/// The onboarding curve: a slow start that climbs faster through four milestones. The points are
/// fractions of the plot, so the milestone markers can sit exactly on the line.
nonisolated struct HabitCurve: Shape {
    var closed = true

    /// Start, then the 7, 21, 66 and 67+ day milestones, in unit space (y grows downward).
    static let points: [CGPoint] = [
        CGPoint(x: 0, y: 1), CGPoint(x: 0.25, y: 0.9), CGPoint(x: 0.5, y: 0.72),
        CGPoint(x: 0.75, y: 0.45), CGPoint(x: 1, y: 0.06),
    ]

    func path(in rect: CGRect) -> Path {
        let pts = Self.points.map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height) }
        var path = Path()
        path.move(to: pts[0])
        // Catmull-Rom through every point, so the line passes through each milestone.
        for i in 0..<(pts.count - 1) {
            let p0 = pts[max(i - 1, 0)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[min(i + 2, pts.count - 1)]
            let c1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6)
            let c2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
            path.addCurve(to: p2, control1: c1, control2: c2)
        }
        if closed {
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }
}
