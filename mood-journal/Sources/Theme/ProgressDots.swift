import SwiftUI

/// The onboarding's row of dots. Passed dots take the four prompt colours in turn.
struct ProgressDots: View {
    let count: Int
    let current: Int

    private let colors = [Theme.accent, Theme.gold, Theme.Tint.sageInk, Theme.Tint.skyInk, Theme.plum, Theme.Tint.roseInk]

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index <= current ? colors[index % colors.count] : Theme.hairline)
                    .frame(width: index == current ? Theme.Size.dot * 2.4 : Theme.Size.dot, height: Theme.Size.dot)
            }
        }
        .animation(Motion.quick, value: current)
        .accessibilityElement()
        .accessibilityLabel("Step \(current + 1) of \(count)")
    }
}
