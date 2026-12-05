import SwiftUI

/// Back arrow, progress bar and Skip/Later, as on every reference question screen.
struct OnboardingHeader: View {
    let progress: Double
    let canGoBack: Bool
    let skipTitle: String?
    let onBack: () -> Void
    let onSkip: () -> Void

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
            .opacity(canGoBack ? 1 : 0)
            .disabled(!canGoBack)
            .accessibilityLabel("Back")
            .accessibilityHidden(!canGoBack)

            ProgressBar(value: progress)
                .frame(maxWidth: 140)
                .frame(maxWidth: .infinity)

            Button(skipTitle ?? "Skip", action: onSkip)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .opacity(skipTitle == nil ? 0 : 1)
                .disabled(skipTitle == nil)
                .accessibilityHidden(skipTitle == nil)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
