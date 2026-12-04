import SwiftUI

/// A thin rounded progress bar that fills toward `value` (0…1).
struct ProgressBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let value: Double
    var tint = Theme.accent
    var height = Theme.Size.meter

    var body: some View {
        Capsule()
            .fill(Theme.sunken)
            .frame(height: height)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(tint)
                        .frame(width: proxy.size.width * min(1, max(0, value)))
                }
            }
            .clipShape(.capsule)
            .animation(Motion.reduced(Motion.fill, reduceMotion: reduceMotion), value: value)
            .accessibilityElement()
            .accessibilityValue(Text(min(1, max(0, value)), format: .percent.precision(.fractionLength(0))))
    }
}
