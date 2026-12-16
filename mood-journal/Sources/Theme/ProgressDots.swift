import SwiftUI

/// The onboarding's row of equal round dots. Passed dots take the prompt colours in turn; the rest
/// stay quiet.
struct ProgressDots: View {
    let count: Int
    let current: Int

    private let colors = [Theme.accent, Theme.gold, Theme.Tint.sageInk, Theme.Tint.skyInk, Theme.plum,
                          Theme.success, Theme.Tint.roseInk, Theme.flame]

    var body: some View {
        HStack(spacing: Theme.Spacing.xs - 2) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index <= current ? colors[index % colors.count] : Theme.hairline)
                    .frame(width: Theme.Size.dot, height: Theme.Size.dot)
                    .scaleEffect(index == current ? 1.15 : 1)
            }
        }
        .animation(Motion.quick, value: current)
        .accessibilityElement()
        .accessibilityLabel("Step \(current + 1) of \(count)")
    }
}
