import SwiftUI

/// The wheel's pointer: a round head with a white dot, tapering to a tip that points down into the rim.
struct WheelPointer: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        let radius = rect.width / 2
        let center = CGPoint(x: rect.midX, y: rect.minY + radius)
        var path = Path()
        path.addArc(center: center, radius: radius, startAngle: .degrees(150), endAngle: .degrees(30), clockwise: false)
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
