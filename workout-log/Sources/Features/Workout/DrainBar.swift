import SwiftUI

/// The 8 pt bar under the rest clock. It drains linearly because it is a clock, not a gesture.
struct DrainBar: View {
    let fraction: Double
    let isDone: Bool

    var body: some View {
        Capsule()
            .fill(Theme.raised)
            .frame(height: Theme.Size.drainBar)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(Theme.accent)
                    .scaleEffect(x: isDone ? 1 : fraction, y: 1, anchor: .leading)
            }
            .accessibilityHidden(true)
    }
}
