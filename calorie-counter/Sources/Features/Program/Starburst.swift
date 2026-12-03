import SwiftUI

/// A seal outline: points alternating between two radii.
struct Starburst: Shape {
    let points: Int

    nonisolated func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * 0.88
        return Path { path in
            for index in 0..<(points * 2) {
                let radius = index.isMultiple(of: 2) ? outer : inner
                let angle = Double(index) * .pi / Double(points) - .pi / 2
                let point = CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
                index == 0 ? path.move(to: point) : path.addLine(to: point)
            }
            path.closeSubpath()
        }
    }
}
