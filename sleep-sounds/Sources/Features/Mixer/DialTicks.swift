import SwiftUI

/// Tick marks every five minutes inside the dial's ring; every third one (15 minutes) is longer.
nonisolated struct DialTicks: Shape {
    var major: Bool
    /// How far in from the edge the ticks start, past the ring.
    var inset: CGFloat
    /// How long each tick is (`Theme.Size.tickLengthMajor` / `tickLengthMinor`).
    var length: CGFloat

    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2 - inset
        for index in 0...DialGeometry.stepCount where (index % 3 == 0) == major {
            let minutes = DialGeometry.range.lowerBound + index * DialGeometry.step
            let radians = DialGeometry.angle(for: minutes) * .pi / 180
            let direction = CGPoint(x: cos(radians), y: sin(radians))
            path.move(to: CGPoint(x: center.x + direction.x * outer, y: center.y + direction.y * outer))
            path.addLine(to: CGPoint(x: center.x + direction.x * (outer - length), y: center.y + direction.y * (outer - length)))
        }
        return path
    }
}
