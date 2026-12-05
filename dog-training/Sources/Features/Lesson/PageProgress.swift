import SwiftUI

/// The row of short bars across the top of a reader, one per page.
struct PageProgress: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index <= current ? Theme.accent : Theme.track)
                    .frame(height: Theme.Size.progressBar / 2)
            }
        }
        .animation(Motion.value, value: current)
        .accessibilityElement()
        .accessibilityLabel("Page \(current + 1) of \(count)")
    }
}
