import SwiftUI

/// Back, a progress bar in the app color, and Skip.
struct OnboardingTopBar: View {
    let progress: Double
    let showsBack: Bool
    let showsSkip: Bool
    var foreground: Color = Theme.secondary
    let onBack: () -> Void
    let onSkip: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if showsBack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .frame(width: Theme.Size.target, height: Theme.Size.target)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Back")
            } else {
                Color.clear.frame(width: Theme.Size.target, height: Theme.Size.target)
            }
            GeometryReader { proxy in
                Capsule()
                    .fill(foreground.opacity(0.2))
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(.tint)
                            .frame(width: proxy.size.width * progress)
                    }
            }
            .frame(height: 6)
            .animation(Motion.fill, value: progress)
            .accessibilityElement()
            .accessibilityLabel("Progress")
            .accessibilityValue("\(Int(progress * 100)) percent")
            if showsSkip {
                Button(action: onSkip) {
                    Text("Skip")
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .frame(minWidth: Theme.Size.target, minHeight: Theme.Size.target)
                        .contentShape(.rect)
                }
            } else {
                Color.clear.frame(width: Theme.Size.target, height: Theme.Size.target)
            }
        }
        .foregroundStyle(foreground)
        .buttonStyle(PressStyle())
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
