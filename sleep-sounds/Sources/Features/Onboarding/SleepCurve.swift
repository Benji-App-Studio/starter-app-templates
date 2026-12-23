import SwiftUI

/// Sleep across a week: a small rise, a dip, then a steady climb to the top right corner.
/// Starts at (0, 0.82) and ends at (1, 0.06) of its rect, where the chart puts its dots.
nonisolated struct SleepCurve: Shape {
    static let start = UnitPoint(x: 0, y: 0.82)
    static let end = UnitPoint(x: 1, y: 0.06)

    func path(in rect: CGRect) -> Path {
        func point(_ x: Double, _ y: Double) -> CGPoint {
            CGPoint(x: rect.minX + rect.width * x, y: rect.minY + rect.height * y)
        }
        var path = Path()
        path.move(to: point(Self.start.x, Self.start.y))
        path.addCurve(to: point(0.3, 0.5), control1: point(0.12, 0.7), control2: point(0.2, 0.48))
        path.addCurve(to: point(0.5, 0.62), control1: point(0.4, 0.52), control2: point(0.44, 0.66))
        path.addCurve(to: point(Self.end.x, Self.end.y), control1: point(0.68, 0.56), control2: point(0.82, 0.12))
        return path
    }
}
