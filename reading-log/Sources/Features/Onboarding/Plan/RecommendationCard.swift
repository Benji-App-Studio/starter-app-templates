import SwiftUI

/// The dark card that closes the plan: the mascot's one recommendation.
struct RecommendationCard: View {
    let text: String
    let headline: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.xs) {
                Mascot(pose: .avatar, size: Theme.Size.tinyAvatar)
                Text("\(AppConfig.mascotName)'s recommendation".uppercased())
                    .font(Theme.Typeface.label)
                    .kerning(0.6)
                    .foregroundStyle(Theme.onNightMuted)
            }
            Text(text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.onNightMuted)
                .fixedSize(horizontal: false, vertical: true)
            Text(headline)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.onNight)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card(padding: Theme.Spacing.lg, fill: Theme.night)
        .accessibilityElement(children: .combine)
    }
}
