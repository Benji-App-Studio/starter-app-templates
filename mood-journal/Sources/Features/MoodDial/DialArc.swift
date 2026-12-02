import SwiftUI

/// The dial's arc as a stroke-ready path.
nonisolated struct DialArc: Shape {
    let geometry: DialGeometry

    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(
            center: geometry.center,
            radius: geometry.radius,
            startAngle: .degrees(DialMetrics.startAngle),
            endAngle: .degrees(DialMetrics.endAngle),
            clockwise: false
        )
        return path
    }
}
