import SwiftUI

/// What Plus adds, one card at a time with page dots. It turns on its own every few seconds
/// unless Reduce Motion is on, and can be swiped.
struct FeatureCarousel: View {
    let features: [PlusFeature]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            TabView(selection: $page) {
                ForEach(Array(features.enumerated()), id: \.element.id) { index, feature in
                    card(feature).tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(minHeight: Theme.Size.smallArt * 1.25)
            PageDots(count: features.count, current: page)
        }
        .task(id: page) {
            guard !reduceMotion else { return }
            try? await Task.sleep(for: Motion.carouselHold)
            withAnimation(Motion.screen) { page = (page + 1) % max(features.count, 1) }
        }
    }

    private func card(_ feature: PlusFeature) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            Image(systemName: feature.symbol)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.warm)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.warmSoft, in: .rect(cornerRadius: Theme.Radius.small))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(feature.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(feature.detail)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .card()
        .padding(.horizontal, Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
    }
}
