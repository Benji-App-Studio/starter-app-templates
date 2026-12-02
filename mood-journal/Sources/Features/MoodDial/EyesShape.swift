import SwiftUI

/// The face's two eyes: they droop a little on low moods and squint on the happiest.
@Animatable
nonisolated struct EyesShape: Shape {
    var progress: Double

    nonisolated func path(in rect: CGRect) -> Path {
        let scale = rect.width / FaceMetrics.box
        let heights = FaceMetrics.eyeHeights
        let height = progress < 0.6
            ? heights.low + (heights.mid - heights.low) * (progress / 0.6)
            : heights.mid + (heights.high - heights.mid) * ((progress - 0.6) / 0.4)
        var path = Path()
        for x in [FaceMetrics.leftEyeX, FaceMetrics.rightEyeX] {
            path.addEllipse(in: CGRect(
                x: (x - FaceMetrics.eyeWidth) * scale,
                y: (FaceMetrics.eyeY - height) * scale,
                width: FaceMetrics.eyeWidth * 2 * scale,
                height: height * 2 * scale
            ))
        }
        return path.offsetBy(dx: rect.minX, dy: rect.minY)
    }
}
