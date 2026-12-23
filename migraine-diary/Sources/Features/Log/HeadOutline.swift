import SwiftUI

/// The head silhouette in a square: an oval skull, a neck, and ears on the front view.
struct HeadOutline: Shape {
    var side: PainZone.Side

    nonisolated func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.addEllipse(in: CGRect(x: rect.minX + w * 0.17, y: rect.minY + h * 0.04, width: w * 0.66, height: h * 0.76))
        path.addRoundedRect(in: CGRect(x: rect.minX + w * 0.35, y: rect.minY + h * 0.68, width: w * 0.30, height: h * 0.30),
                            cornerSize: CGSize(width: w * 0.06, height: w * 0.06))
        if side == .front {
            path.addEllipse(in: CGRect(x: rect.minX + w * 0.11, y: rect.minY + h * 0.36, width: w * 0.10, height: h * 0.16))
            path.addEllipse(in: CGRect(x: rect.minX + w * 0.79, y: rect.minY + h * 0.36, width: w * 0.10, height: h * 0.16))
        }
        return path.normalized()
    }
}
