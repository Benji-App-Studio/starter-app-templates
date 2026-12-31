import SwiftUI

/// One band of light. Its upper edge rises over the screen like a hill, then its lower edge follows.
struct DawnBand: Shape {
    var progress: Double
    /// How far this band is behind the first.
    let lag: Double

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    nonisolated func path(in rect: CGRect) -> Path {
        let hill = rect.height * 0.2
        // The first band leads on the way in; on the way out the last one is under it, so it leads there.
        let rise = min(max((progress - lag) / (1 - lag), 0), 1), leave = min(max((progress - 1) / (1 - (0.18 - lag)), 0), 1)
        let top = rect.maxY + hill - rise * (rect.height + hill * 2)
        let bottom = rect.maxY + hill - leave * (rect.height + hill * 2)
        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: top + hill))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: top + hill), control: CGPoint(x: rect.midX, y: top - hill))
            path.addLine(to: CGPoint(x: rect.maxX, y: bottom + hill))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: bottom + hill), control: CGPoint(x: rect.midX, y: bottom - hill))
            path.closeSubpath()
        }
    }
}
