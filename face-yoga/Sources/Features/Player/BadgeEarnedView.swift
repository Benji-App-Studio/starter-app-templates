import SwiftUI

/// A badge just earned, on a dark page: the medal with a burst of confetti, its name, what it was
/// for and the day. Continue moves on; Share sends a picture of the medal card.
struct BadgeEarnedView: View {
    let badge: Badge
    let onContinue: () -> Void

    @Environment(\.displayScale) private var displayScale
    @State private var shown = 0
    @State private var card: Image?

    var body: some View {
        // Scrolls when large text makes it taller than the screen; the buttons stay at the bottom.
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                BadgeMedal(badge: badge, isEarned: true)
                    .frame(width: Theme.Size.medal, height: Theme.Size.medal)
                    .overlay { ConfettiBurst().frame(width: Theme.Size.heroArt * 1.2, height: Theme.Size.heroArt * 1.2) }
                    .padding(.top, Theme.Spacing.section * 2)
                VStack(spacing: Theme.Spacing.xs) {
                    Text("New badge")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.onArt.opacity(0.7))
                    Text(badge.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.onArt)
                        .accessibilityAddTraits(.isHeader)
                    Text(badge.detail)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.onArt.opacity(0.8))
                    Text(Date.now, format: .dateTime.day().month(.wide).year())
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.onArt.opacity(0.6))
                        .padding(.top, Theme.Spacing.xxs)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: "Continue", fill: Theme.onArt, ink: Theme.inkOnArt, action: onContinue)
                if let card {
                    ShareLink(item: card, preview: SharePreview(badge.title, image: card)) {
                        Text("Share")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.onArt)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.Size.primaryButton)
                            .overlay { Capsule().strokeBorder(Theme.onArt.opacity(0.7), lineWidth: Theme.Stroke.hairline * 1.5) }
                            .contentShape(.capsule)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xs)
            .background(Theme.stage)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .background(Theme.stage.ignoresSafeArea())
        .sensoryFeedback(.success, trigger: shown)
        .onAppear {
            shown += 1
            card = renderCard()
        }
    }

    /// The picture that Share sends: the medal, the name and the day on the app's paper.
    private func renderCard() -> Image? {
        let renderer = ImageRenderer(content: BadgeShareCard(badge: badge))
        renderer.scale = displayScale
        return renderer.uiImage.map { Image(uiImage: $0) }
    }
}

/// The card Share sends.
private struct BadgeShareCard: View {
    let badge: Badge

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text(AppConfig.name)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
            BadgeMedal(badge: badge, isEarned: true)
                .frame(width: 180, height: 180)
            Text(badge.title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            Text(Date.now, format: .dateTime.day().month(.wide).year())
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
        }
        .padding(40)
        .frame(width: 340)
        .background(Theme.paper)
        .environment(\.colorScheme, .light)
    }
}
