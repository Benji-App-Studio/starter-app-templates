import SwiftUI

/// The tinted top of the offer card: a rectangle whose lower edge sags into a soft curve, so the
/// price pill can sit across it.
struct ArcBand: Shape {
    var sag: CGFloat = 28

    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - sag))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - sag),
                          control: CGPoint(x: rect.midX, y: rect.maxY + sag))
        path.closeSubpath()
        return path
    }
}
