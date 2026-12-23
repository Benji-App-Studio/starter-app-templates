import SwiftUI

/// One exercise in the library: badge, name and muscle, and its rank crest or "Unranked".
struct LibraryRow: View {
    let exercise: ExerciseInfo
    let rank: ExerciseRank?

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ExerciseIcon(muscle: exercise.muscle, name: exercise.name)
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text(exercise.name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Text(exercise.isCustom ? "\(exercise.muscle.rawValue), your exercise" : exercise.muscle.rawValue)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let rank {
                VStack(spacing: Theme.Spacing.hair) {
                    RankCrest(tier: rank.tier)
                    Text(rank.tier.title)
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.muted)
                }
            } else {
                Text("Unranked")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Image(systemName: "chevron.right")
                .font(Theme.Icon.chevron)
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
