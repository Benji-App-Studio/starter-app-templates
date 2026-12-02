import SwiftUI

/// A bar filled toward a goal: steel track, chalk-amber fill, clamped to 0…1. A full bar alone never
/// says "over"; the row's words do.
struct Meter: View {
    let fraction: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var clamped: Double { fraction.isFinite ? min(1, max(0, fraction)) : 0 }

    var body: some View {
        Capsule()
            .fill(Theme.track)
            .frame(height: Theme.Size.meter)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(Theme.accent)
                    .scaleEffect(x: clamped, y: 1, anchor: .leading)
            }
            .animation(reduceMotion ? nil : Motion.step, value: clamped)
            .accessibilityHidden(true)
    }
}
