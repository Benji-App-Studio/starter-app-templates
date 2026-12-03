import SwiftUI

/// "Preparing your sleep plan": four facts, a ring that fills, then the paywall.
struct LoaderStep: View {
    let step: OnboardingStep
    let onFinish: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0

    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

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
                Image(systemName: progress >= 1 ? "checkmark" : "moon.stars.fill")
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(Theme.onSky)
                    .contentTransition(.symbolEffect(.replace))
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
        .task {
            withAnimation(Motion.animation(Motion.build, reduceMotion: reduceMotion)) { progress = 1 }
            try? await Task.sleep(for: .seconds(2.8))
            onFinish()
        }
    }
}
