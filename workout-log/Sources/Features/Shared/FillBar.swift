import SwiftUI

/// A rounded progress bar that fills with a spring when its value changes.
struct FillBar: View {
    /// 0…1.
    let value: Double
    var tint: Color = Theme.accent
    var height: CGFloat = Theme.Size.progressBar

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.track)
                Capsule()
                    .fill(tint)
                    .frame(width: max(height, proxy.size.width * min(max(value, 0), 1)))
                    .opacity(value > 0 ? 1 : 0)
            }
        }
        .frame(height: height)
        .animation(Motion.fill, value: value)
        .accessibilityElement()
        .accessibilityValue(Text(value, format: .percent.precision(.fractionLength(0))))
    }
}
