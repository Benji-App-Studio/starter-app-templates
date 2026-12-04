import SwiftUI

/// A piece of the My Plan path: an S-curve from one card's anchor at the bottom to the next card's
/// anchor at the top.
nonisolated struct PlanConnector: Shape {
    /// Where it starts at the bottom and ends at the top, as fractions of the width.
    let from: CGFloat
    let to: CGFloat

    func path(in rect: CGRect) -> Path {
        let start = CGPoint(x: rect.width * from, y: rect.maxY)
        let end = CGPoint(x: rect.width * to, y: rect.minY)
        return Path { path in
            path.move(to: start)
            path.addCurve(
                to: end,
                control1: CGPoint(x: start.x, y: rect.midY),
                control2: CGPoint(x: end.x, y: rect.midY)
            )
        }
    }
}
