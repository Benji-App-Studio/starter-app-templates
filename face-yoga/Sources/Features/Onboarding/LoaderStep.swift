import SwiftUI

/// "Generating": four lines fill one after another while sample reviews rotate underneath, then
/// onboarding ends. With Reduce Motion the lines step to full without sliding.
struct LoaderStep: View {
    let title: String
    let onNext: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: [Double] = Array(repeating: 0, count: OnboardingConfig.loaderLines.count)
    @State private var review = 0
    @State private var finished = 0

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Text(title)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                ArtImage(name: Art.plan)
                    .frame(width: Theme.Size.stepArt * 0.8, height: Theme.Size.stepArt * 0.8)
                    .background { Circle().fill(Tint.sky.color).padding(-Theme.Spacing.sm) }
                VStack(spacing: Theme.Spacing.lg) {
                    ForEach(OnboardingConfig.loaderLines.indices, id: \.self) { index in
                        LoaderLine(title: OnboardingConfig.loaderLines[index], progress: progress[index])
                    }
                }
                VStack(spacing: Theme.Spacing.md) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: "laurel.leading")
                        Text(ShowcaseConfig.loaderHeading)
                            .font(Theme.Typeface.headline)
                            .multilineTextAlignment(.center)
                        Image(systemName: "laurel.trailing")
                    }
                    .foregroundStyle(Theme.ink)
                    reviewCard(ShowcaseConfig.loaderReviews[review])
                        .id(review)
                        .transition(.opacity)
                }
                .padding(.top, Theme.Spacing.md)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .sensoryFeedback(.success, trigger: finished)
        .task { await run() }
    }

    private func reviewCard(_ item: ShowcaseConfig.Review) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(decorative: item.art)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .clipShape(.circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(item.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(item.text)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .card()
        .accessibilityElement(children: .combine)
    }

    private func run() async {
        for index in progress.indices {
            if reduceMotion {
                progress[index] = 1
            } else {
                withAnimation(.smooth(duration: Motion.loaderLine)) { progress[index] = 1 }
            }
            try? await Task.sleep(for: .seconds(Motion.loaderLine))
            if index == 1 {
                withAnimation(Motion.screen) { review = (review + 1) % ShowcaseConfig.loaderReviews.count }
            }
        }
        finished += 1
        try? await Task.sleep(for: .seconds(0.6))
        onNext()
    }
}
