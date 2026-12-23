import SwiftUI

/// Page dots under a paged view: the current one stretches into an ember pill.
struct PageDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? Theme.accent : Theme.track)
                    .frame(width: index == current ? Theme.Spacing.xl : Theme.Spacing.xs, height: Theme.Spacing.xs)
            }
        }
        .motion(Motion.quick, value: current)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(current + 1) of \(count)")
    }
}
