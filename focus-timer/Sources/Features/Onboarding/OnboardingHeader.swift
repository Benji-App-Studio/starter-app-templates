import SwiftUI

/// Back on the left and the progress as a row of timer ticks, one per step.
struct OnboardingHeader: View {
    let count: Int
    let index: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Label("Back", systemImage: "chevron.left")
                    .labelStyle(.iconOnly)
                    .font(Theme.Typeface.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .opacity(index == 0 ? 0 : 1)
            .disabled(index == 0)

            Spacer(minLength: 0)

            HStack(spacing: Theme.Spacing.xs) {
                ForEach(0..<count, id: \.self) { item in
                    Capsule()
                        .fill(item <= index ? Theme.accent : Theme.hairline)
                        .frame(width: Theme.Size.progressTick.width, height: Theme.Size.progressTick.height)
                }
            }
            .animation(Motion.step, value: index)
            .accessibilityElement()
            .accessibilityLabel("Step \(index + 1) of \(count)")

            Spacer(minLength: 0)

            Color.clear
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .accessibilityHidden(true)
        }
    }
}
