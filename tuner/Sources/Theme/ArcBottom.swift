import SwiftUI

/// A rectangle whose bottom edge bows downward in a soft arc, like the reference's welcome photo.
/// `depth` is how far the middle of the bottom edge sits below its corners.
nonisolated struct ArcBottom: Shape {
    var depth: CGFloat = Theme.Spacing.section * 1.5

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let corner = rect.maxY - depth
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: corner))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: corner), control: CGPoint(x: rect.midX, y: rect.maxY + depth))
        path.closeSubpath()
        return path
    }
}
