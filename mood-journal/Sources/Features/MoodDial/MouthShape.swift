import SwiftUI

/// The face's mouth: one quadratic curve whose bend follows the mood continuously, from a frown
/// (0) to a smile (1). `@Animatable` lets it morph when the face settles onto a mood.
@Animatable
nonisolated struct MouthShape: Shape {
    var progress: Double

    nonisolated func path(in rect: CGRect) -> Path {
        let scale = rect.width / FaceMetrics.box
        let curve = FaceMetrics.mouthCurve * (progress * 2 - 1)
        let y = FaceMetrics.mouthYLow + (FaceMetrics.mouthYHigh - FaceMetrics.mouthYLow) * progress
        var path = Path()
        path.move(to: CGPoint(x: FaceMetrics.mouthLeft * scale, y: y * scale))
        path.addQuadCurve(
            to: CGPoint(x: FaceMetrics.mouthRight * scale, y: y * scale),
            control: CGPoint(x: FaceMetrics.box / 2 * scale, y: (y + curve) * scale)
        )
        return path.offsetBy(dx: rect.minX, dy: rect.minY)
    }
}
