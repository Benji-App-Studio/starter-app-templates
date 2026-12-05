import SwiftUI

/// The progress dashes at the top of each onboarding page.
struct OnboardingDashes: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(0..<total, id: \.self) { index in
                Capsule()
                    .fill(index < current ? Theme.accent : Theme.track)
                    .frame(height: Theme.Size.meterThin)
            }
        }
        .animation(Motion.step, value: current)
        .accessibilityElement()
        .accessibilityLabel("Step \(current) of \(total)")
    }
}
