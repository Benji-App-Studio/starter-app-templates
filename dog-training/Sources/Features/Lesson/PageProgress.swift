import SwiftUI

/// The pages of a reader as short bars on a light capsule over the scene; the bar of the open page is long.
struct PageProgress: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs + 2) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index <= current ? Theme.accent : Theme.outline)
                    .frame(width: index == current ? 24 : 8, height: 8)
            }
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(height: Theme.Size.chrome)
        .background(Theme.surface.opacity(0.92), in: .capsule)
        .motion(Motion.value, value: current)
        .accessibilityElement()
        .accessibilityLabel("Page \(min(current + 1, count)) of \(count)")
    }
}
