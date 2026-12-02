import SwiftUI

/// The goal marker: a dot on the ring at `position` (twelve o'clock on the timer).
nonisolated struct RingMarker: Shape {
    var position: Double = 0
    var stroke: CGFloat

    nonisolated func path(in rect: CGRect) -> Path {
        let ring = RingGeometry(in: rect, stroke: stroke)
        let point = ring.point(at: position, radius: ring.radius)
        let size = stroke + Theme.Ring.markerBorder * 2
        return Path(ellipseIn: CGRect(x: point.x - size / 2, y: point.y - size / 2, width: size, height: size))
    }
}
