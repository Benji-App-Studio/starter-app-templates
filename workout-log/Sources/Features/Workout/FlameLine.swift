import SwiftUI

/// The part of a flame that burns: everything under a waving line that climbs from the foot (0) to the
/// tip (1).
nonisolated struct FlameLine: Shape {
    var height: Double

    var animatableData: Double {
        get { height }
        set { height = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let wave = rect.height * 0.09
        let level = rect.maxY + wave - (rect.height + 2 * wave) * height
        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            for step in 0...24 {
                let share = Double(step) / 24
                let lift = sin(share * 3 * .pi + height * 9) * wave
                path.addLine(to: CGPoint(x: rect.minX + rect.width * share, y: level + lift))
            }
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}
