import SwiftUI

/// A ring on a track that fills to `progress`, with any content in the middle.
struct CycleRing<Center: View>: View {
    let progress: Double
    let color: Color
    let size: CGFloat
    let lineWidth: CGFloat
    @ViewBuilder let center: Center
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle().stroke(Theme.track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            center
        }
        .frame(width: size, height: size)
        .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: progress)
    }
}
