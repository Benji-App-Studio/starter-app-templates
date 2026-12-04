import SwiftUI

/// A section opener on the warm fill: Pip, a heading, one line and "Let's go!". The text scrolls
/// at large sizes; the button stays pinned at the bottom.
struct HeroStep: View {
    let title: String
    let subtitle: String?
    let pose: MascotPose
    let onNext: () -> Void

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content.frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .statusBarScrim(Theme.hero)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Let's go!", action: onNext)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .background(Theme.hero)
        }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: Theme.Spacing.md)
            Mascot(pose: pose, size: Theme.Size.heroArt)
            VStack(spacing: Theme.Spacing.sm) {
                Text(title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink.opacity(0.75))
                }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: Theme.Spacing.md)
        }
    }
}
