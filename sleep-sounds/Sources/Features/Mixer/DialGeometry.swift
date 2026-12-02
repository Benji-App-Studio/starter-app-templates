import Foundation

/// The timer dial's numbers: 5 to 120 minutes in five-minute steps over a 300° sweep with the gap
/// at the bottom. Angles are in degrees, clockwise from three o'clock, as SwiftUI draws them.
nonisolated enum DialGeometry {
    static let range = 5...120
    static let step = 5
    static let sweep = 300.0
    /// Where the sweep starts: the bottom-left edge of the gap.
    static let startAngle = 90 + (360 - sweep) / 2

    static var stepCount: Int { (range.upperBound - range.lowerBound) / step }

    /// 0...1 along the sweep.
    static func fraction(for minutes: Int) -> Double {
        Double(minutes - range.lowerBound) / Double(range.upperBound - range.lowerBound)
    }

    static func angle(for minutes: Int) -> Double {
        startAngle + fraction(for: minutes) * sweep
    }

    /// The minutes under a touch at `point` on a dial `size` points wide, snapped to a step.
    /// Touches in the gap stick to the nearer end.
    static func minutes(at point: CGPoint, size: CGFloat) -> Int {
        let center = size / 2
        var degrees = atan2(point.y - center, point.x - center) * 180 / .pi
        degrees = (degrees - startAngle).truncatingRemainder(dividingBy: 360)
        if degrees < 0 { degrees += 360 }
        if degrees > sweep {
            degrees = degrees > sweep + (360 - sweep) / 2 ? 0 : sweep
        }
        let raw = Double(range.lowerBound) + degrees / sweep * Double(range.upperBound - range.lowerBound)
        let snapped = Int((raw / Double(step)).rounded()) * step
        return min(range.upperBound, max(range.lowerBound, snapped))
    }
}
