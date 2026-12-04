import SwiftUI

struct SocialProofVisual: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .cheer, size: Theme.Size.stepArt)
            VStack(spacing: Theme.Spacing.xs) {
                Text(ShowcaseConfig.socialProofUsers)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                Text("use a daily plan like yours")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity)
            .card(padding: Theme.Spacing.lg)
            VStack(spacing: Theme.Spacing.xs) {
                Text(ShowcaseConfig.socialProofShare)
                    .font(Theme.Typeface.bigNumber)
                    .foregroundStyle(Theme.accent)
                Text(ShowcaseConfig.socialProofLine)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .card(padding: Theme.Spacing.lg)
        }
    }
}
