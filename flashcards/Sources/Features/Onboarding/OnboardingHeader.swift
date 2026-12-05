import SwiftUI

struct OnboardingHeader: View {
    let progress: Double
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button { onBack() } label: {
                Label("Back", systemImage: "chevron.left")
                    .labelStyle(.iconOnly)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
            }
            ProgressView(value: progress)
                .tint(Theme.accent)
                .animation(Motion.fill, value: progress)
                .accessibilityLabel("Onboarding progress")
            Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
        }
    }
}
