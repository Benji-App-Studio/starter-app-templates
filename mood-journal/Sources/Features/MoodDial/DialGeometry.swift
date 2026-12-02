import Foundation

/// Where the arc and the face sit for a given width. The radius is capped so the face and its halo
/// stay inside the width at both ends of the arc.
nonisolated struct DialGeometry {
    let width: CGFloat
    let radius: CGFloat
    let center: CGPoint
    let height: CGFloat

    init(width: CGFloat) {
        let width = max(width, DialMetrics.faceSize * 2)
        let endTilt = cos((180 - DialMetrics.startAngle) * .pi / 180)
        let fitting = (width / 2 - DialMetrics.faceSize / 2 - DialMetrics.halo) / endTilt
        radius = min(width * DialMetrics.radiusShare, fitting)
        center = CGPoint(x: width / 2, y: radius + DialMetrics.faceSize / 2 + DialMetrics.topInset)
        let endY = center.y + radius * sin(DialMetrics.startAngle * .pi / 180)
        height = endY + DialMetrics.faceSize / 2 + DialMetrics.bottomInset
        self.width = width
    }

    /// The point on the arc for a position, 0 (awful, left) to 1 (great, right).
    func point(at progress: Double) -> CGPoint {
        let degrees = DialMetrics.startAngle + (DialMetrics.endAngle - DialMetrics.startAngle) * progress
        let angle = degrees * .pi / 180
        return CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
    }

    /// Maps a finger's x between the arc's two ends to a position.
    func progress(forX x: CGFloat) -> Double {
        let left = point(at: 0).x
        let right = point(at: 1).x
        return min(1, max(0, (x - left) / (right - left)))
    }
}
