import SwiftUI

/// The back arrow and one progress bar across all fourteen steps.
struct OnboardingHeader: View {
    let position: Int
    let canGoBack: Bool
    let onBack: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .opacity(canGoBack ? 1 : 0)
            .disabled(!canGoBack)
            .accessibilityLabel("Back")
            .accessibilityHidden(!canGoBack)

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.well)
                    Capsule()
                        .fill(Theme.accent)
                        .frame(width: proxy.size.width * Double(position) / Double(OnboardingStep.total))
                }
            }
            .frame(height: Theme.Size.progressBar)
            .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: position)
            .accessibilityElement()
            .accessibilityLabel("Step \(position) of \(OnboardingStep.total)")

            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
