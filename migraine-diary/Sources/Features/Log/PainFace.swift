import SwiftUI

/// A round face on the pain colour. The brows tilt and the mouth bends from a soft smile at 0
/// to a frown at 10; the eyes squeeze shut near the top. Every part follows the level smoothly.
struct PainFace: View {
    let level: Double
    let isSet: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(isSet ? Theme.pain(Int(level.rounded())) : Theme.well)
            FaceFeatures(level: level)
                .stroke(isSet ? Theme.onPain(Int(level.rounded())) : Theme.faint,
                        style: StrokeStyle(lineWidth: Theme.Stroke.head * 1.6, lineCap: .round, lineJoin: .round))
                .padding(Theme.Spacing.lg)
        }
        .accessibilityHidden(true)
    }
}
