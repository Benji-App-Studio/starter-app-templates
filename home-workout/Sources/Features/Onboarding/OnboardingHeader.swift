import SwiftUI

/// The back arrow and a short centred progress bar across all fourteen steps.
struct OnboardingHeader: View {
    let position: Int
    let canGoBack: Bool
    let onBack: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .foregroundStyle(Theme.accent)
                        .frame(width: 36, height: 36)
                        .background(Theme.accentSoft, in: .circle)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .opacity(canGoBack ? 1 : 0)
                .disabled(!canGoBack)
                .accessibilityLabel("Back")
                .accessibilityHidden(!canGoBack)
                Spacer()
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.accentSoft)
                    Capsule()
                        .fill(Theme.accent)
                        .frame(width: proxy.size.width * Double(position) / Double(OnboardingStep.total))
                }
            }
            .frame(width: 180, height: Theme.Size.progressBar)
            .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: position)
            .accessibilityElement()
            .accessibilityLabel("Step \(position) of \(OnboardingStep.total)")
        }
        .frame(height: Theme.Size.tapTarget)
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
