import SwiftUI

/// The onboarding curve: a dip of resistance, then a steady climb that levels off high.
nonisolated struct HabitCurve: Shape {
    var closed = true

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: 0, y: h * 0.7))
        path.addCurve(to: CGPoint(x: w * 0.3, y: h * 0.8), control1: CGPoint(x: w * 0.12, y: h * 0.55), control2: CGPoint(x: w * 0.2, y: h * 0.85))
        path.addCurve(to: CGPoint(x: w * 0.7, y: h * 0.35), control1: CGPoint(x: w * 0.45, y: h * 0.75), control2: CGPoint(x: w * 0.55, y: h * 0.4))
        path.addCurve(to: CGPoint(x: w, y: h * 0.2), control1: CGPoint(x: w * 0.82, y: h * 0.3), control2: CGPoint(x: w * 0.9, y: h * 0.2))
        if closed {
            path.addLine(to: CGPoint(x: w, y: h))
            path.addLine(to: CGPoint(x: 0, y: h))
            path.closeSubpath()
        }
        return path
    }
}
