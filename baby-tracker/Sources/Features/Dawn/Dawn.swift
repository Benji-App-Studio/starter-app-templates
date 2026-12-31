import SwiftUI

/// The light of the sunrise with the sun on its edge. Under Reduce Motion it only comes and goes.
struct Dawn: View, Animatable {
    var progress: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size, sun = min(size.width * 0.42, 190)
            ZStack(alignment: .top) {
                if reduceMotion {
                    Theme.Dawn.high.opacity(1 - abs(progress - 1))
                } else {
                    // Three bands of light, each a little behind the one before it.
                    ForEach(Array([Theme.Dawn.edge, Theme.Dawn.middle, Theme.Dawn.high].enumerated()), id: \.offset) { index, color in
                        DawnBand(progress: progress, lag: Double(index) * 0.09).fill(color)
                    }
                    Image("art-sun")
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: sun)
                        .rotationEffect(.degrees(progress * 70))
                        .position(x: size.width / 2, y: size.height * 1.25 - progress * size.height * 0.79)
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
