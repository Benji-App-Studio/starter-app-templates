import SwiftUI

/// A rounded bar that fills to `value` (0...1).
struct ProgressBar: View {
    let value: Double
    var tint = Theme.accent
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.well)
                Capsule().fill(tint).frame(width: max(8, proxy.size.width * min(1, max(0, value))))
            }
        }
        .frame(height: 8)
        .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: value)
        .accessibilityHidden(true)
    }
}
