import SwiftUI

/// Milk up to a level, with a surface that can tip to one side.
struct MilkSurface: Shape {
    var level: Double
    /// How far one side of the surface stands above the other, as a share of the height.
    var tilt: Double

    nonisolated var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(level, tilt) }
        set { (level, tilt) = (newValue.first, newValue.second) }
    }

    nonisolated func path(in rect: CGRect) -> Path {
        guard level > 0.002 else { return Path() }
        let top = rect.maxY - rect.height * level, tip = rect.height * tilt
        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: top - tip))
            path.addCurve(to: CGPoint(x: rect.maxX, y: top + tip),
                          control1: CGPoint(x: rect.minX + rect.width * 0.35, y: top - tip * 1.6),
                          control2: CGPoint(x: rect.minX + rect.width * 0.65, y: top + tip * 1.6))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}
