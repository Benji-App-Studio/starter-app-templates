import SwiftUI

/// A smooth line through points given in 0…1 of the rect (y down). With `closed`, the area under
/// the line down to the bottom edge, for the soft fill beneath a chart line.
nonisolated struct SmoothCurve: Shape {
    let points: [CGPoint]
    var closed = false

    func path(in rect: CGRect) -> Path {
        let mapped = points.map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height) }
        return Path { path in
            guard let first = mapped.first, let last = mapped.last else { return }
            path.move(to: first)
            for index in 1..<mapped.count {
                let previous = mapped[index - 1]
                let point = mapped[index]
                let midX = (previous.x + point.x) / 2
                path.addCurve(to: point, control1: CGPoint(x: midX, y: previous.y), control2: CGPoint(x: midX, y: point.y))
            }
            if closed {
                path.addLine(to: CGPoint(x: last.x, y: rect.maxY))
                path.addLine(to: CGPoint(x: first.x, y: rect.maxY))
                path.closeSubpath()
            }
        }
    }

    /// The point at `t` of the rect for placing dots and labels.
    static func position(_ point: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(x: point.x * size.width, y: point.y * size.height)
    }
}
