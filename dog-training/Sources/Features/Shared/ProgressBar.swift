import SwiftUI

/// A rounded progress bar that animates its fill.
struct ProgressBar: View {
    let value: Double
    var fill: Color = Theme.accent
    var track: Color = Theme.track
    var height: CGFloat = Theme.Size.progressBar

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule().fill(fill)
                    .frame(width: max(value > 0 ? height : 0, proxy.size.width * min(max(value, 0), 1)))
            }
        }
        .frame(height: height)
        .motion(Motion.value, value: value)
        .accessibilityElement()
        .accessibilityValue("\(Int(min(max(value, 0), 1) * 100)) percent")
    }
}
