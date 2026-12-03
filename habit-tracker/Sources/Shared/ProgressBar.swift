import SwiftUI

/// A rounded bar filled to `value` (0…1).
struct ProgressBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let value: Double
    var color: Color = Theme.accent
    var height: CGFloat = Theme.Size.progressBar

    var body: some View {
        Capsule()
            .fill(Theme.track)
            .frame(height: height)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(color)
                        .frame(width: proxy.size.width * min(max(value, 0), 1))
                }
            }
            .clipShape(.capsule)
            .animation(reduceMotion ? nil : Motion.fill, value: value)
            .accessibilityHidden(true)
    }
}
