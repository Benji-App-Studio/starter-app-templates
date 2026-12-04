import SwiftUI

/// The back arrow and the progress line across the top of every question.
struct OnboardingHeader: View {
    let progress: Double
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule().fill(Theme.accent)
                        .frame(width: max(Theme.Size.progressBar, proxy.size.width * progress))
                }
            }
            .frame(height: Theme.Size.progressBar)
            .animation(Motion.value, value: progress)
            .accessibilityElement()
            .accessibilityLabel("Progress")
            .accessibilityValue("\(Int(progress * 100)) percent")

            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
