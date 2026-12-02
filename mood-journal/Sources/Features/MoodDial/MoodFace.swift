import SwiftUI

/// The app's own face: a disc in the mood colour whose mouth and eyes morph continuously between a
/// frown and a squinting smile as `progress` moves from 0 (awful) to 1 (great).
struct MoodFace: View {
    let progress: Double
    var size: CGFloat = DialMetrics.faceSize

    var body: some View {
        let scale = size / FaceMetrics.box
        ZStack {
            Circle()
                .fill(Theme.mood(at: progress))
                .padding((FaceMetrics.box / 2 - FaceMetrics.radius) * scale)
            EyesShape(progress: progress)
                .fill(Theme.faceInk(at: progress))
            MouthShape(progress: progress)
                .stroke(Theme.faceInk(at: progress), style: StrokeStyle(lineWidth: FaceMetrics.mouthStroke * scale, lineCap: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
