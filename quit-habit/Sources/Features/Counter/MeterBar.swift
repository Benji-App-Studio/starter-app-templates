import SwiftUI

/// A thin progress bar that fills from the leading edge.
struct MeterBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let value: Double
    let tint: Color

    var body: some View {
        Capsule()
            .fill(Theme.sunken)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(tint)
                    .scaleEffect(x: min(1, max(0, value)), anchor: .leading)
                    .animation(reduceMotion ? nil : Motion.fill, value: value)
            }
            .frame(height: Theme.Size.meter)
            .clipShape(.capsule)
            .accessibilityHidden(true)
    }
}
