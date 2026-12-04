import SwiftUI

/// One rank change on the finish summary: the new crest, the exercise, and where it came from.
struct RankUpRow: View {
    let change: RankUp

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            RankCrest(tier: change.to, size: Theme.Size.rankSmall)
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text(change.name)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(change.from.map { "\($0.title) → \(change.to.title)" } ?? "First rank: \(change.to.title)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "arrow.up.circle.fill")
                .font(Theme.Icon.large)
                .foregroundStyle(Theme.success)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.row)
        .accessibilityElement(children: .combine)
    }
}
