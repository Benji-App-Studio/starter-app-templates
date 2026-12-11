import SwiftUI

/// A smooth line through evenly spaced values from 0 (bottom) to 1 (top).
nonisolated struct ChartCurve: Shape {
    let values: [Double]

    func path(in rect: CGRect) -> Path {
        let points = values.enumerated().map { index, value in
            CGPoint(x: rect.minX + rect.width * Double(index) / Double(max(1, values.count - 1)),
                    y: rect.minY + rect.height * (1 - value))
        }
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        for (a, b) in zip(points, points.dropFirst()) {
            let mid = (a.x + b.x) / 2
            path.addCurve(to: b, control1: CGPoint(x: mid, y: a.y), control2: CGPoint(x: mid, y: b.y))
        }
        return path
    }
}
