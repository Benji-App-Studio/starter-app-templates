import SwiftUI

/// Centred page dots across the top of a reader: the current page a larger accent dot, the rest
/// small outline-coloured dots, as the reference shows them.
struct PageProgress: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index == current ? Theme.accent : (index < current ? Theme.accent.opacity(0.45) : Theme.outline))
                    .frame(width: index == current ? Theme.Size.dotActive : Theme.Size.dot,
                           height: index == current ? Theme.Size.dotActive : Theme.Size.dot)
            }
        }
        .frame(maxWidth: .infinity)
        .motion(Motion.value, value: current)
        .accessibilityElement()
        .accessibilityLabel("Page \(current + 1) of \(count)")
    }
}
