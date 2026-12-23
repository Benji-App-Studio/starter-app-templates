import SwiftUI

/// The page dots under the feature slides; the current one stretches into a short bar.
struct PageDots: View {
    let count: Int
    let current: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? Theme.accent : Theme.track)
                    .frame(width: index == current ? Theme.Spacing.lg : Theme.Spacing.xs, height: Theme.Spacing.xs)
            }
        }
        .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: current)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(current + 1) of \(count)")
    }
}
