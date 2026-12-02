import SwiftUI

/// The bar under the rest clock (8 pt in the panel, 4 pt in the strip above the keyboard). It drains
/// linearly because it is a clock, not a gesture.
struct DrainBar: View {
    let fraction: Double
    let isDone: Bool
    var height = Theme.Size.drainBar

    var body: some View {
        Capsule()
            .fill(Theme.raised)
            .frame(height: height)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(Theme.accent)
                    .scaleEffect(x: isDone ? 1 : fraction, y: 1, anchor: .leading)
            }
            .accessibilityHidden(true)
    }
}
