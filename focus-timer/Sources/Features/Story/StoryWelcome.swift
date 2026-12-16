import SwiftUI

/// The first screen: the pet in a framed tile, the app's name and what it is.
struct StoryWelcome: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: Theme.Spacing.md)
            PetView(skin: Catalog.defaultSkin, pose: .idle, size: Theme.Size.pose * 0.7)
                .padding(Theme.Spacing.md)
                .background(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous).fill(Theme.cream))
                .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous).strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
                .background(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous).fill(Theme.ink).offset(y: Theme.Edge.card))
            VStack(spacing: Theme.Spacing.xs) {
                Text(StoryConfig.welcomeTitle)
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(Theme.onSky)
                    .accessibilityAddTraits(.isHeader)
                Text(StoryConfig.welcomeSubtitle)
                    .font(Theme.Typeface.label)
                    .tracking(Theme.Typeface.tracking)
                    .foregroundStyle(Theme.onSkySecondary)
                    .multilineTextAlignment(.center)
            }
            Spacer(minLength: Theme.Spacing.md)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
