import SwiftUI

/// A thin rounded bar that fills left to right. Used by the onboarding header and the loader.
struct ProgressBar: View {
    let value: Double
    var height: CGFloat = Theme.Size.progressBar
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.track)
                Capsule()
                    .fill(Theme.accent)
                    .frame(width: max(height, proxy.size.width * min(max(value, 0), 1)))
            }
        }
        .frame(height: height)
        .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: value)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int((value * 100).rounded())) percent")
    }
}
