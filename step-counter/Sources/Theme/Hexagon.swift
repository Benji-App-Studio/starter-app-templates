import SwiftUI

/// The pointy-top hexagon every award badge is drawn in, with softened corners.
nonisolated struct Hexagon: Shape {
    func path(in rect: CGRect) -> Path {
        let width = rect.width
        let height = rect.height
        let points = [
            CGPoint(x: width * 0.5, y: 0),
            CGPoint(x: width, y: height * 0.25),
            CGPoint(x: width, y: height * 0.75),
            CGPoint(x: width * 0.5, y: height),
            CGPoint(x: 0, y: height * 0.75),
            CGPoint(x: 0, y: height * 0.25),
        ]
        var path = Path()
        let radius = min(width, height) * 0.08
        for index in points.indices {
            let current = points[index]
            let next = points[(index + 1) % points.count]
            let previous = points[(index + points.count - 1) % points.count]
            let start = interpolate(current, previous, radius)
            let end = interpolate(current, next, radius)
            if index == 0 { path.move(to: start) } else { path.addLine(to: start) }
            path.addQuadCurve(to: end, control: current)
        }
        path.closeSubpath()
        return path.offsetBy(dx: rect.minX, dy: rect.minY)
    }

    private func interpolate(_ from: CGPoint, _ to: CGPoint, _ distance: CGFloat) -> CGPoint {
        let dx = to.x - from.x
        let dy = to.y - from.y
        let length = max(1, sqrt(dx * dx + dy * dy))
        return CGPoint(x: from.x + dx / length * distance, y: from.y + dy / length * distance)
    }
}
