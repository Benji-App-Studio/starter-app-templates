import SwiftUI

/// An arc on the ring's centre line from `start` for `length` (shares of the circle, clockwise
/// from twelve o'clock). Both animate, so an answer can sweep the arc to a new window.
@Animatable
nonisolated struct RingArc: Shape {
    var start: Double
    var length: Double
    @AnimatableIgnored var stroke: CGFloat

    nonisolated func path(in rect: CGRect) -> Path {
        let ring = RingGeometry(in: rect, stroke: stroke)
        var path = Path()
        guard length > 0.0005 else { return path }
        path.addArc(
            center: ring.center,
            radius: ring.radius,
            startAngle: .radians(RingGeometry.angle(start)),
            endAngle: .radians(RingGeometry.angle(start + min(length, 1))),
            clockwise: false
        )
        return path
    }
}
