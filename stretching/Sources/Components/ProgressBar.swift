import SwiftUI

/// A thin rounded bar, used for onboarding progress, program progress and status points.
struct ProgressBar: View {
    let value: Double
    var tint: Color = Theme.accent
    var height: CGFloat = Theme.Size.progressBar
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.well)
                Capsule()
                    .fill(tint)
                    .frame(width: max(height, proxy.size.width * min(max(value, 0), 1)))
            }
        }
        .frame(height: height)
        .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: value)
        .accessibilityElement()
        .accessibilityValue(Text("\(Int((min(max(value, 0), 1) * 100).rounded())) percent"))
    }
}
