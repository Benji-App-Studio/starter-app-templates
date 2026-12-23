import SwiftUI

/// The back arrow and, on the quiz questions, the progress line.
struct OnboardingHeader: View {
    /// Nil hides the line (info pages) and keeps the arrow.
    let progress: Double?
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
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
                        .frame(width: max(Theme.Size.progressBar, proxy.size.width * (progress ?? 0)))
                }
            }
            .frame(height: Theme.Size.progressBar)
            .opacity(progress == nil ? 0 : 1)
            .animation(Motion.value, value: progress)
            .accessibilityElement()
            .accessibilityLabel("Progress")
            .accessibilityValue("\(Int((progress ?? 0) * 100)) percent")
            .accessibilityHidden(progress == nil)

            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .background(Theme.background)
    }
}
