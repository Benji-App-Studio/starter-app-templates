import SwiftUI

/// "Preparing your sleep plan": a laurel, four facts on gold-edged tiles, and a thin gold ring
/// that fills around the words, then the paywall.
struct LoaderStep: View {
    let step: OnboardingStep
    let onFinish: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var progress: CGFloat = 0
    /// Set once the ring has finished drawing, so the check never appears before it.
    @State private var isDone = false

    /// Two tiles a row; one at the largest sizes, so no label is split mid-word.
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            laurel
            Text(OnboardingConfig.loaderHeadline)
                .font(Theme.Typeface.cardTitle)
                .foregroundStyle(Theme.onSky)
                .multilineTextAlignment(.center)
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(OnboardingConfig.stats, id: \.label) { StatTile(stat: $0) }
            }
            .padding(.horizontal, Theme.Spacing.sm)
            ring
        }
        .padding(.top, Theme.Spacing.md)
        .sensoryFeedback(.success, trigger: isDone) { _, done in done }
        .task {
            withAnimation(Motion.animation(Motion.build, reduceMotion: reduceMotion)) { progress = 1 }
            try? await Task.sleep(for: .seconds(2.4))
            isDone = true
            try? await Task.sleep(for: .seconds(0.6))
            onFinish()
        }
    }

    private var laurel: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "star.fill").font(Theme.Typeface.caption)
                Image(systemName: "star.fill").font(Theme.Typeface.headline)
                Image(systemName: "star.fill").font(Theme.Typeface.caption)
            }
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "laurel.leading").font(.largeTitle)
                Text(OnboardingConfig.loaderBadge)
                    .font(Theme.Typeface.kicker)
                    .multilineTextAlignment(.center)
                    .fixedSize()
                Image(systemName: "laurel.trailing").font(.largeTitle)
            }
        }
        .foregroundStyle(Theme.moon)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(OnboardingConfig.loaderBadge.replacingOccurrences(of: "\n", with: " "))
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(Theme.moon.opacity(0.12), lineWidth: 3)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Theme.moon, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Group {
                if isDone {
                    Image(systemName: "checkmark")
                        .font(Theme.Typeface.hero)
                        .transition(.opacity)
                } else {
                    Text(step.title)
                        .font(Theme.Typeface.caption)
                        .multilineTextAlignment(.center)
                        .padding(Theme.Spacing.lg)
                        .transition(.opacity)
                }
            }
            .foregroundStyle(Theme.onSky)
            .animation(Motion.quick, value: isDone)
        }
        .frame(width: 132, height: 132)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isDone ? "Your plan is ready" : step.title)
    }
}
