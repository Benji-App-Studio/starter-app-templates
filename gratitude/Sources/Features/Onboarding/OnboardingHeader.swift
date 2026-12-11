import SwiftUI

/// Back chevron and the thin progress bar at the top of steps two to nine.
struct OnboardingHeader: View {
    let progress: Double
    let back: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: back) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")

            Capsule()
                .fill(Theme.hairline)
                .frame(height: Theme.Size.progressBar)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(Theme.success)
                            .frame(width: proxy.size.width * progress)
                    }
                }
                .clipShape(.capsule)
                .animation(Motion.value, value: progress)
                .accessibilityElement()
                .accessibilityLabel("Progress")
                .accessibilityValue(Text(progress, format: .percent.precision(.fractionLength(0))))

            Color.clear.frame(width: Theme.Size.tapTarget, height: 1)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.background)
    }
}
