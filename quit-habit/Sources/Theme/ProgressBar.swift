import SwiftUI

/// A thin progress bar that fills toward `value` (0…1). Rounded by default; the quiz bar on the top
/// edge is square so it runs flush across the screen.
struct ProgressBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let value: Double
    var tint = Theme.accent
    var height = Theme.Size.meter
    var isSquare = false

    var body: some View {
        Rectangle()
            .fill(Theme.sunken)
            .frame(height: height)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Rectangle()
                        .fill(tint)
                        .frame(width: proxy.size.width * min(1, max(0, value)))
                }
            }
            .clipShape(.rect(cornerRadius: isSquare ? 0 : height / 2))
            .animation(Motion.reduced(Motion.fill, reduceMotion: reduceMotion), value: value)
            .accessibilityElement()
            .accessibilityValue(Text(min(1, max(0, value)), format: .percent.precision(.fractionLength(0))))
    }
}
