import SwiftUI

/// One step of the rank ladder: crest, tier name, and what it takes. The current tier is mint;
/// tiers already passed show a check.
struct RankLadderRow: View {
    let tier: RankTier
    let requirement: String
    let isCurrent: Bool
    let isReached: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            RankCrest(tier: tier, size: Theme.Size.rankSmall * 1.4)
                .opacity(isReached || isCurrent ? 1 : Theme.Opacity.disabled)
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text(tier.title.uppercased())
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(isCurrent ? Theme.select : isReached ? Theme.ink : Theme.muted)
                Text(requirement)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .monospacedDigit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if isCurrent {
                Text("You")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, Theme.Spacing.hair)
                    .background(Theme.select, in: .capsule)
            } else if isReached {
                Image(systemName: "checkmark.circle.fill")
                    .font(Theme.Icon.row)
                    .foregroundStyle(Theme.success)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .background(isCurrent ? Theme.selectTint : .clear, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            if isCurrent {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(Theme.select, lineWidth: Theme.Size.selectBorder)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
    }
}
