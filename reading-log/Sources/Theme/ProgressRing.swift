import SwiftUI

/// A ring that fills clockwise from the top. The fill animates with the value spring.
struct ProgressRing: View {
    /// 0...1. Values above 1 show a full ring.
    let progress: Double
    var lineWidth: CGFloat = Theme.Stroke.ring
    var tint: ThemeColor = Theme.accent
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle().stroke(Theme.track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(lineWidth / 2)
        .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: progress)
        .accessibilityHidden(true)
    }
}
