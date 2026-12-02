import SwiftUI

/// A leaf of the streak plant: two curves from the stem out to a point.
nonisolated struct PlantLeaf {
    let origin: CGPoint
    let angle: Double
    let length: CGFloat

    func path(scale: CGFloat) -> Path {
        let l = length
        var path = Path()
        path.move(to: .zero)
        path.addCurve(to: CGPoint(x: l, y: 0), control1: CGPoint(x: l * 0.3, y: -l * 0.45), control2: CGPoint(x: l * 0.85, y: -l * 0.4))
        path.addCurve(to: .zero, control1: CGPoint(x: l * 0.85, y: l * 0.4), control2: CGPoint(x: l * 0.3, y: l * 0.45))
        let transform = CGAffineTransform(scaleX: scale, y: scale)
            .translatedBy(x: origin.x, y: origin.y)
            .rotated(by: angle * .pi / 180)
        return path.applying(transform)
    }
}
