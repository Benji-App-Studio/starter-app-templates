import SwiftUI

/// Back and progress. Progress is four printed bars that fill with ink.
struct OnboardingHeader: View {
    let count: Int
    let index: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            IconButton(title: "Back", systemImage: "chevron.left", action: onBack)
                .opacity(index == 0 ? 0 : 1)
                .disabled(index == 0)

            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<count, id: \.self) { item in
                    Rectangle()
                        .fill(item <= index ? Theme.ink : Theme.track)
                        .frame(height: Theme.Size.progressBar)
                }
            }
            .animation(Motion.step, value: index)
            .accessibilityElement()
            .accessibilityLabel("Step \(index + 1) of \(count)")

            Color.clear
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
    }
}
