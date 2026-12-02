import SwiftUI

/// Back on the left and four dots in the middle: the progress, filling as you go.
struct OnboardingHeader: View {
    let count: Int
    let index: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button("Back", systemImage: "chevron.left", action: onBack)
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .opacity(index == 0 ? 0 : 1)
                .disabled(index == 0)
                .accessibilityHidden(index == 0)
                .animation(Motion.quick, value: index)

            HStack(spacing: Theme.Spacing.xs) {
                ForEach(0..<count, id: \.self) { item in
                    Circle()
                        .fill(item <= index ? Theme.accent : Theme.track)
                        .frame(width: Theme.Size.progressDot, height: Theme.Size.progressDot)
                }
            }
            .frame(maxWidth: .infinity)
            .animation(Motion.step, value: index)
            .accessibilityElement()
            .accessibilityLabel("Step \(index + 1) of \(count)")

            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
    }
}
