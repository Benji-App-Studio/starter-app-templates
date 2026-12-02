import SwiftUI

/// One weekday's arc of the week ring, drawn clockwise from 12 o'clock.
nonisolated struct RingSegment: Shape {
    let index: Int
    let count: Int
    /// Degrees left empty between neighbouring arcs, before the round caps.
    let gap: Double

    nonisolated func path(in rect: CGRect) -> Path {
        let span = 360.0 / Double(count)
        let start = Double(index) * span + gap / 2 - 90
        let end = Double(index + 1) * span - gap / 2 - 90
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: min(rect.width, rect.height) / 2,
            startAngle: .degrees(start),
            endAngle: .degrees(end),
            clockwise: false
        )
        return path
    }
}
