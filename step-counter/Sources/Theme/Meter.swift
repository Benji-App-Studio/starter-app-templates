import SwiftUI

/// A thin rounded progress bar that fills from the leading edge.
struct Meter: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let value: Double
    var tint: Color = Theme.accent
    var height: CGFloat = 8

    var body: some View {
        Capsule()
            .fill(Theme.track)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(tint)
                        .frame(width: max(height, proxy.size.width * min(1, max(0, value))))
                        .opacity(value > 0 ? 1 : 0)
                }
            }
            .frame(height: height)
            .animation(Motion.gated(Motion.fill, reduceMotion: reduceMotion), value: value)
            .accessibilityHidden(true)
    }
}
