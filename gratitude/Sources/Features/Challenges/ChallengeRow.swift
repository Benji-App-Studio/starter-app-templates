import SwiftUI

/// A challenge in the list: art, title, subtitle, length, and a padlock or a completed tick.
struct ChallengeRow: View {
    let challenge: Challenge
    let isLocked: Bool
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ArtImage(challenge.art)
                .frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(challenge.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Text(challenge.subtitle)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                Text("\(challenge.days.count) days")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if isLocked {
                LockBadge()
            } else if isCompleted {
                Image(systemName: "checkmark.seal.fill")
                    .font(.title3)
                    .foregroundStyle(Theme.success)
                    .accessibilityLabel("Completed")
            } else {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline)
        }
        .accessibilityElement(children: .combine)
    }
}
