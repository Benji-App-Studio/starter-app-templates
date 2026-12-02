import SwiftUI

/// A vertical tick across the full height of its frame at `share` of the width (clamped inside it).
nonisolated struct PaceTick: Shape {
    let share: Double

    nonisolated func path(in rect: CGRect) -> Path {
        let x = rect.minX + rect.width * min(1, max(0, share))
        var path = Path()
        path.move(to: CGPoint(x: x, y: rect.minY))
        path.addLine(to: CGPoint(x: x, y: rect.maxY))
        return path
    }
}
