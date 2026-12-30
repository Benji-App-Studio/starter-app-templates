import SwiftUI

/// A check as one line, so it can be drawn with `trim`.
nonisolated struct CheckMark: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.55))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.36, y: rect.minY + rect.height * 0.86))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.16))
        return path
    }
}
