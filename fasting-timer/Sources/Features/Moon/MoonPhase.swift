import SwiftUI

/// The lit part of a moon, waxing from the right: `lit` 0 is a new moon, 0.5 a half moon, 1 full.
/// The right edge follows the disc; the terminator is a half ellipse whose width shrinks to zero
/// at the half moon and then bulges the other way.
@Animatable
nonisolated struct MoonPhase: Shape {
    var lit: Double

    private static let samples = 24

    nonisolated func path(in rect: CGRect) -> Path {
        let share = min(max(lit, 0), 1)
        var path = Path()
        guard share > 0.001 else { return path }
        let radius = min(rect.width, rect.height) / 2
        let center = CGPoint(x: rect.midX, y: rect.midY)
        guard share < 0.999 else {
            path.addEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
            return path
        }
        // Down the bright limb from the top to the bottom.
        path.move(to: CGPoint(x: center.x, y: center.y - radius))
        path.addArc(center: center, radius: radius, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
        // Back up the terminator: right of centre while a crescent, left of it once gibbous.
        let bulge = radius * (1 - 2 * share)
        for step in 1...Self.samples {
            let angle = Double(step) / Double(Self.samples) * .pi
            path.addLine(to: CGPoint(x: center.x + bulge * sin(angle), y: center.y + radius * cos(angle)))
        }
        path.closeSubpath()
        return path
    }
}
