import CoreGraphics
import Foundation

/// Where the ring's parts sit inside a square. Every ring shape and the label layout share it, so
/// the arc, the ticks, the marker and the centre labels can never drift apart.
nonisolated struct RingGeometry {
    let center: CGPoint
    /// Radius of the arc's centre line.
    let radius: CGFloat
    let stroke: CGFloat

    init(in rect: CGRect, stroke: CGFloat) {
        let side = min(rect.width, rect.height)
        let padding = Theme.Ring.tickGap + Theme.Ring.tickLength + Theme.Ring.majorTickWidth
        center = CGPoint(x: rect.midX, y: rect.midY)
        radius = max(0, side / 2 - padding - stroke / 2)
        self.stroke = stroke
    }

    /// The square inside the hole that the centre labels may use.
    var labelSide: CGFloat { max(0, (radius - stroke / 2) * 2 * Theme.Ring.holeFill) }

    var tickInner: CGFloat { radius + stroke / 2 + Theme.Ring.tickGap }
    var tickOuter: CGFloat { tickInner + Theme.Ring.tickLength }

    /// A share of the circle, clockwise from twelve o'clock, as an angle in radians.
    static func angle(_ fraction: Double) -> Double {
        fraction * 2 * .pi - .pi / 2
    }

    func point(at fraction: Double, radius: CGFloat) -> CGPoint {
        let angle = Self.angle(fraction)
        return CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
    }
}
