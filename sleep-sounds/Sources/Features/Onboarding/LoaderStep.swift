import SwiftUI

/// "Preparing your sleep plan": four facts, a ring that fills, then the paywall.
struct LoaderStep: View {
    let step: OnboardingStep
    let onFinish: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0
    /// Set once the ring has finished drawing, so the check never appears before it.
    @State private var isDone = false

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Two tiles a row; one at the largest sizes, so no label is split mid-word.
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(OnboardingConfig.stats, id: \.label) { StatTile(stat: $0) }
            }
            ZStack {
                Circle()
                    .stroke(Theme.skyStroke, lineWidth: 8)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Theme.moon, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: isDone ? "checkmark" : "moon.stars.fill")
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(Theme.onSky)
                    .contentTransition(.symbolEffect(.replace))
                    .animation(Motion.quick, value: isDone)
            }
            .frame(width: 120, height: 120)
            .accessibilityHidden(true)
            Text(step.title)
                .font(Theme.Typeface.hero)
                .foregroundStyle(Theme.onSky)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, Theme.Spacing.xl)
        .sensoryFeedback(.success, trigger: isDone) { _, done in done }
        .task {
            withAnimation(Motion.animation(Motion.build, reduceMotion: reduceMotion)) { progress = 1 }
            try? await Task.sleep(for: .seconds(2.4))
            isDone = true
            try? await Task.sleep(for: .seconds(0.6))
            onFinish()
        }
    }
}
