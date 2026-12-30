import SwiftUI

/// The seconds of one phase as a row of drops. They fill one by one.
struct BreathDrops: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let total: Int
    let left: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(0..<total, id: \.self) { index in
                let isFull = index <= total - left
                Capsule()
                    .fill(Theme.ink.opacity(isFull ? 0.75 : 0.18))
                    .frame(width: isFull && !reduceMotion ? Theme.Size.breathDrop * 2.4 : Theme.Size.breathDrop, height: Theme.Size.breathDrop)
            }
        }
        .animation(Motion.melt, value: left)
        .accessibilityHidden(true)
    }
}
