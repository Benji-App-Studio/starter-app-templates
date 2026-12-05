import SwiftUI

/// The moon and stars over the sleep timer. The stars twinkle slowly while the timer runs,
/// and hold still under Reduce Motion.
struct SleepStars: View {
    let isRunning: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var glow = false

    var body: some View {
        ZStack {
            ArtIcon(name: "icon-sleep", size: 72)
            ForEach(0..<4, id: \.self) { index in
                Image(systemName: "sparkle")
                    .font(.system(size: [12, 9, 14, 8][index]))
                    .foregroundStyle(Theme.Tint.feed.opacity(0.9))
                    .offset(x: [-62, 58, 44, -40][index], y: [-18, -26, 22, 26][index])
                    .opacity(isRunning && glow ? [1, 0.4, 0.8, 0.5][index] : 0.7)
            }
        }
        .frame(height: 84)
        .accessibilityHidden(true)
        .onAppear { glow = true }
        .animation(isRunning && !reduceMotion ? .smooth(duration: 1.6).repeatForever(autoreverses: true) : Motion.quick, value: glow)
        .animation(Motion.quick, value: isRunning)
    }
}
