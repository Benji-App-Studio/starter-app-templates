import SwiftUI

/// The page indicator: a long capsule for the current page, dots for the others.
struct PageDots: View {
    let count: Int
    let current: Int
    var color: Color = Theme.ink

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? color : Theme.hairline)
                    .frame(width: index == current ? 20 : 6, height: 6)
            }
        }
        .animation(Motion.quick, value: current)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(current + 1) of \(count)")
    }
}
