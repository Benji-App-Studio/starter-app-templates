import SwiftUI

/// A thin progress bar that fills from the leading edge: a stretch of the counter's route, a run's
/// length against the longest, a trigger's share.
struct MeterBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let value: Double
    let tint: Color
    var height: CGFloat = Theme.Size.meter

    var body: some View {
        Capsule()
            .fill(Theme.sunken)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(tint)
                    .scaleEffect(x: min(1, max(0, value.isFinite ? value : 0)), anchor: .leading)
                    .animation(reduceMotion ? nil : Motion.fill, value: value)
            }
            .frame(height: height)
            .clipShape(.capsule)
            .accessibilityHidden(true)
    }
}
