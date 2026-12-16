import SwiftUI

/// One paywall slide: the feature's picture on a round plate with Quill peeking in at the corner,
/// then its name and one line about it.
struct FeatureSlide: View {
    let slide: PaywallSlide

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(art: slide.art)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.featureArt, height: Theme.Size.featureArt)
                .frame(width: Theme.Size.featurePlate, height: Theme.Size.featurePlate)
                .background(Theme.surface, in: .circle)
                .overlay(alignment: .bottomTrailing) {
                    QuillAvatar(size: Theme.Size.avatar)
                        .padding(Theme.Spacing.xxs)
                        .background(Theme.background, in: .circle)
                        .offset(x: Theme.Spacing.xs, y: Theme.Spacing.xxs)
                }
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xxs) {
                Text(slide.title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                Text(slide.text)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Theme.Spacing.section)
        .accessibilityElement(children: .combine)
    }
}
