import SwiftUI

/// The rising line on the reinforcement page: a gentle S from a restless start to a rested week.
nonisolated struct SleepCurve: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY * 0.85))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.12),
            control1: CGPoint(x: rect.width * 0.45, y: rect.maxY * 0.95),
            control2: CGPoint(x: rect.width * 0.55, y: rect.minY)
        )
        return path
    }
}
