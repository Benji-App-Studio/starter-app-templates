import SwiftUI

/// Everything below `level` (0 at the bottom, 1 at the top), animatable so the drink rises smoothly.
nonisolated struct LevelFill: Shape {
    var level: Double

    var animatableData: Double {
        get { level }
        set { level = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let top = rect.maxY - rect.height * min(1, max(0, level))
        return Path(CGRect(x: rect.minX, y: top, width: rect.width, height: rect.maxY - top))
    }
}
