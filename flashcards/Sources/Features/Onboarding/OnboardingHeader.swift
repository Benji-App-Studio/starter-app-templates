import SwiftUI

/// Back arrow and a thin ink progress line, the same on every step that has them.
struct OnboardingHeader: View {
    let progress: Double
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button { onBack() } label: {
                Label("Back", systemImage: "arrow.left")
                    .labelStyle(.iconOnly)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.hairline)
                    Capsule()
                        .fill(Theme.ink)
                        .frame(width: max(12, proxy.size.width * progress))
                }
            }
            .frame(height: 4)
            .padding(.horizontal, Theme.Spacing.lg)
            .animation(Motion.fill, value: progress)
            .accessibilityElement()
            .accessibilityLabel("Onboarding progress")
            .accessibilityValue(Text(progress, format: .percent.precision(.fractionLength(0))))
            Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
        }
    }
}
