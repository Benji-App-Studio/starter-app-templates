import SwiftUI

/// The face as it rides the dial: the face inside a lifted ring.
struct DialFaceToken: View {
    let progress: Double

    var body: some View {
        MoodFace(progress: progress)
            .padding(DialMetrics.halo)
            .background(Theme.lifted.opacity(Theme.Opacity.halo), in: .circle)
    }
}
