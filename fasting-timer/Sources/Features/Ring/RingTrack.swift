import SwiftUI

/// The full, empty ring the arc runs on.
nonisolated struct RingTrack: Shape {
    var stroke: CGFloat

    nonisolated func path(in rect: CGRect) -> Path {
        let ring = RingGeometry(in: rect, stroke: stroke)
        return Path(ellipseIn: CGRect(
            x: ring.center.x - ring.radius,
            y: ring.center.y - ring.radius,
            width: ring.radius * 2,
            height: ring.radius * 2
        ))
    }
}
