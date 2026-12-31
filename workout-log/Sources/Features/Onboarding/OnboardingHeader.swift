import SwiftUI

/// Back arrow and the thin chapter progress bar on top of the question pages.
struct OnboardingHeader: View {
    let progress: Double
    var showsProgress = true
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Image(systemName: "arrow.left")
                    .font(Theme.Icon.bar)
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")
            FillBar(value: progress, tint: Theme.accent, height: Theme.Size.questBar, glossy: true)
                .opacity(showsProgress ? 1 : 0)
        }
        .padding(.leading, Theme.Spacing.xs)
        .padding(.trailing, Theme.Spacing.gutter)
        .frame(height: Theme.Size.tapTarget)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
