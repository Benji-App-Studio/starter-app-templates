import SwiftUI

/// An ease-in curve from the bottom left to the top right. `closed` adds the area underneath.
nonisolated struct RisingCurve: Shape {
    var closed = false

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let start = CGPoint(x: rect.minX, y: rect.maxY - rect.height * 0.12)
        let end = CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.14)
        path.move(to: start)
        path.addCurve(
            to: end,
            control1: CGPoint(x: rect.minX + rect.width * 0.45, y: rect.maxY - rect.height * 0.1),
            control2: CGPoint(x: rect.minX + rect.width * 0.6, y: rect.minY + rect.height * 0.2)
        )
        if closed {
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }
}
