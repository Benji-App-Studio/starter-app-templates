import SwiftUI

/// The coloured wedge of the dial: from 12 o'clock clockwise through `degrees`.
@Animatable
nonisolated struct DialWedge: Shape {
    var degrees: Double

    nonisolated func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        guard degrees > 0.01 else { return path }
        if degrees >= 359.99 {
            path.addEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
            return path
        }
        path.move(to: center)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(-90),
            endAngle: .degrees(-90 + degrees),
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}
