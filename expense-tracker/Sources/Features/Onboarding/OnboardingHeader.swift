import SwiftUI

/// Back and progress. It never moves or changes size between steps.
struct OnboardingHeader: View {
    let count: Int
    let index: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Label("Back", systemImage: "chevron.left")
                    .labelStyle(.iconOnly)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .opacity(index == 0 ? 0 : 1)
            .disabled(index == 0)
            .accessibilityHidden(index == 0)

            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<count, id: \.self) { item in
                    Rectangle()
                        .fill(item <= index ? Theme.ink : Theme.rule)
                        .frame(height: Theme.Size.progressRule)
                }
            }
            .animation(Motion.step, value: index)
            .accessibilityElement()
            .accessibilityLabel("Step \(index + 1) of \(count)")

            Color.clear.frame(width: Theme.Size.hit, height: Theme.Size.hit)
        }
    }
}
