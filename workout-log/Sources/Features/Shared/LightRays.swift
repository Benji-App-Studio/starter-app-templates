import SwiftUI

/// Twelve thin wedges from the centre.
nonisolated struct LightRays: Shape {
    var count = 12

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = max(rect.width, rect.height)
        let wedge = Double.pi / Double(count)
        return Path { path in
            for index in 0..<count {
                let start = Double(index) * 2 * wedge
                path.move(to: center)
                path.addLine(to: CGPoint(x: center.x + radius * cos(start), y: center.y + radius * sin(start)))
                path.addLine(to: CGPoint(x: center.x + radius * cos(start + wedge * 0.6),
                                         y: center.y + radius * sin(start + wedge * 0.6)))
                path.closeSubpath()
            }
        }
    }
}
