import SwiftUI

/// The bar under the rest clock. It drains linearly because it is a clock, not a gesture.
struct DrainBar: View {
    let fraction: Double
    let isDone: Bool

    var body: some View {
        Capsule()
            .fill(isDone ? .clear : Theme.track)
            .frame(height: Theme.Size.xxsBar)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(Theme.accent)
                    .scaleEffect(x: isDone ? 0 : fraction, y: 1, anchor: .leading)
            }
            .accessibilityHidden(true)
    }
}
