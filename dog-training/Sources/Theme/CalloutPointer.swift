import SwiftUI

/// The small triangle under a callout, pointing down at what it explains.
nonisolated struct CalloutPointer: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.midX + 2, y: rect.maxY - 1),
                          control: CGPoint(x: rect.midX + 4, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.midX - 2, y: rect.maxY - 1),
                          control: CGPoint(x: rect.midX, y: rect.maxY + 1))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.minY),
                          control: CGPoint(x: rect.midX - 4, y: rect.midY))
        path.closeSubpath()
        return path
    }
}
