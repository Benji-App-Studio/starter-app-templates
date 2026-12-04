import SwiftUI

/// The feature tour's segmented progress: one capsule per page, the current one in accent.
struct TourSegments: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? Theme.accent : Theme.track)
                    .frame(height: Theme.Size.progressBar)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(height: Theme.Size.tapTarget)
        .animation(Motion.fill, value: current)
        .accessibilityElement()
        .accessibilityLabel("Page \(current + 1) of \(count)")
    }
}
