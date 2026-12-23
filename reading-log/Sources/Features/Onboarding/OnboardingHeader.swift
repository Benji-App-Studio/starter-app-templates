import SwiftUI

/// The back arrow, the progress line and Skip across the top of every question.
struct OnboardingHeader: View {
    let progress: Double
    let canSkip: Bool
    let onBack: () -> Void
    let onSkip: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack {
                IconButton(systemImage: "chevron.left", label: "Back", action: onBack)
                Spacer()
                if canSkip {
                    LinkButton(title: "Skip", action: onSkip)
                        .transition(.opacity)
                }
            }
            .frame(height: Theme.Size.tapTarget)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule().fill(Theme.accent)
                        .frame(width: max(Theme.Size.progressBar, proxy.size.width * progress))
                }
            }
            .frame(height: Theme.Size.progressBar)
            .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: progress)
            .accessibilityElement()
            .accessibilityLabel("Progress")
            .accessibilityValue("\(Int(progress * 100)) percent")
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.sm)
        .background(Theme.background)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
