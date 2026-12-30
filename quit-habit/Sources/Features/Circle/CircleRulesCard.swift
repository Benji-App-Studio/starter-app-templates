import SwiftUI

/// What the Circle is for: the art beside the text, or above it at accessibility sizes.
struct CircleRulesCard: View {
    var body: some View {
        AdaptiveStack(alignment: .leading, rowAlignment: .top, spacing: Theme.Spacing.md) {
            Art.circleCampfire.image
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.exploreArt)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Circle rules")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text("Be kind to yourself. Write what's true for you today. Every post stays on this iPhone.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .card(tint: Theme.accentWash)
    }
}
