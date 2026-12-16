import SwiftUI

/// A rectangle whose top edge is a long, gentle wave: the waterline of the goal quiz page.
nonisolated struct WaveEdge: Shape {
    var amplitude: CGFloat = 5

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let top = rect.minY + amplitude
        path.move(to: CGPoint(x: rect.minX, y: top))
        let steps = 48
        for step in 0...steps {
            let x = rect.minX + rect.width * CGFloat(step) / CGFloat(steps)
            let y = top - sin(CGFloat(step) / CGFloat(steps) * .pi * 1.4 + 0.3) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
