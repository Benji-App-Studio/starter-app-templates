import SwiftUI

/// Quiet lines inside the head so front and back read at a glance: closed eyes, nose and mouth
/// on the front, a hairline and parting on the back.
struct HeadDetails: Shape {
    var side: PainZone.Side

    nonisolated func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        func point(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: rect.minX + w * x, y: rect.minY + h * y) }
        var path = Path()
        if side == .front {
            for x in [0.385, 0.615] {
                path.move(to: point(x - 0.06, 0.42))
                path.addQuadCurve(to: point(x + 0.06, 0.42), control: point(x, 0.45))
            }
            path.move(to: point(0.5, 0.45))
            path.addQuadCurve(to: point(0.47, 0.55), control: point(0.49, 0.52))
            path.addLine(to: point(0.52, 0.55))
            path.move(to: point(0.43, 0.63))
            path.addQuadCurve(to: point(0.57, 0.63), control: point(0.5, 0.66))
        } else {
            path.move(to: point(0.5, 0.06))
            path.addLine(to: point(0.5, 0.20))
            path.move(to: point(0.26, 0.62))
            path.addQuadCurve(to: point(0.74, 0.62), control: point(0.5, 0.72))
        }
        return path
    }
}
