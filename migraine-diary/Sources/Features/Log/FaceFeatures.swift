import SwiftUI

/// The brows, eyes and mouth of `PainFace` as one stroked shape, so the level animates.
struct FaceFeatures: Shape {
    var level: Double

    var animatableData: Double {
        get { level }
        set { level = newValue }
    }

    nonisolated func path(in rect: CGRect) -> Path {
        let t = min(max(level / 10, 0), 1)
        let w = rect.width
        let h = rect.height
        var path = Path()

        // Brows: flat at 0, tilted up toward the middle at 10.
        let browY = rect.minY + h * 0.24
        let tilt = h * 0.10 * t
        path.move(to: CGPoint(x: rect.minX + w * 0.18, y: browY))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.40, y: browY - tilt))
        path.move(to: CGPoint(x: rect.minX + w * 0.82, y: browY))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.60, y: browY - tilt))

        // Eyes: open dots that close into lines as the pain rises.
        let eyeY = rect.minY + h * 0.42
        let open = h * 0.07 * (1 - t)
        for x in [0.30, 0.70] {
            let cx = rect.minX + w * x
            path.move(to: CGPoint(x: cx - w * 0.06, y: eyeY))
            path.addQuadCurve(to: CGPoint(x: cx + w * 0.06, y: eyeY), control: CGPoint(x: cx, y: eyeY - open))
            path.addQuadCurve(to: CGPoint(x: cx - w * 0.06, y: eyeY), control: CGPoint(x: cx, y: eyeY + open))
        }

        // Mouth: a smile at 0, a straight line at 4, a frown at 10.
        let mouthY = rect.minY + h * 0.74
        let bend = h * 0.16 * (0.4 - t)
        path.move(to: CGPoint(x: rect.minX + w * 0.28, y: mouthY))
        path.addQuadCurve(to: CGPoint(x: rect.minX + w * 0.72, y: mouthY),
                          control: CGPoint(x: rect.midX, y: mouthY + bend * 2))
        return path
    }
}
